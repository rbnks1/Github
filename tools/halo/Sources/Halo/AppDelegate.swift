import AppKit
import AVFoundation
import Carbon

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private let statusLine = NSMenuItem(title: "Ready — hold ⌥ Space and speak", action: nil, keyEquivalent: "")
    private var talkKey: HotKey?
    private var escKey: HotKey?

    private let speech = SpeechInput()
    private let synth = AVSpeechSynthesizer()
    private let overlay = ScreenOverlay()
    private let panel = AnswerPanel()
    private let hud = CaptionHUD()

    private var holding = false
    private var busy = false
    private var currentTask: Task<Void, Never>?
    private var screenshotTask: Task<Screenshot?, Never>?
    private var activeScreen: NSScreen = NSScreen.main ?? NSScreen.screens[0]

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildMenu()
        talkKey = HotKey(keyCode: UInt32(kVK_Space), modifiers: UInt32(optionKey)) { [weak self] pressed in
            MainActor.assumeIsolated { self?.talkKey(pressed: pressed) }
        }
        if talkKey == nil { setStatus("⌥ Space is taken by another app") }

        SpeechInput.requestPermissions { [weak self] speechOK, micOK in
            if !speechOK || !micOK { self?.setStatus("Needs Microphone + Speech Recognition permission") }
        }
        if !ScreenCapture.hasPermission { ScreenCapture.requestPermission() }
        if KeyStore.apiKey() == nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self.promptForAPIKey() }
        }
    }

    // MARK: Menu

    private func buildMenu() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.image = NSImage(systemSymbolName: "circle.circle", accessibilityDescription: "Halo")
        let menu = NSMenu()
        statusLine.isEnabled = false
        menu.addItem(statusLine)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Ask by Typing…", action: #selector(askByTyping), keyEquivalent: "").target = self
        menu.addItem(withTitle: "Clear Screen", action: #selector(clearAll), keyEquivalent: "").target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: "Set Anthropic API Key…", action: #selector(promptForAPIKey), keyEquivalent: "").target = self
        menu.addItem(withTitle: "Open Privacy Settings…", action: #selector(openPrivacy), keyEquivalent: "").target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Halo", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem.menu = menu
    }

    private func setStatus(_ text: String) { statusLine.title = text }

    // MARK: Push to talk

    private func talkKey(pressed: Bool) {
        if pressed {
            guard !holding else { return } // ignore key repeat
            holding = true
            startListening()
        } else if holding {
            holding = false
            finishListening()
        }
    }

    private func startListening() {
        currentTask?.cancel()
        synth.stopSpeaking(at: .immediate)
        clearAll()
        activeScreen = ScreenCapture.activeScreen()
        // Take the screenshot now, while the user is looking at what they're asking about.
        let screen = activeScreen
        screenshotTask = Task { try? await ScreenCapture.capture(screen: screen) }
        hud.show("Listening…", mode: .listening, on: screen)
        setStatus("Listening…")
        do {
            try speech.start { [weak self] partial in
                guard let self, self.holding else { return }
                self.hud.show(partial, mode: .listening, on: self.activeScreen)
            }
        } catch {
            fail(error.localizedDescription)
        }
    }

    private func finishListening() {
        Task {
            let text = await speech.stop()
            guard !text.isEmpty else {
                hud.show("I didn't catch that.", mode: .error, on: activeScreen)
                hud.hide(after: 2)
                setStatus("Ready — hold ⌥ Space and speak")
                return
            }
            ask(text)
        }
    }

    @objc private func askByTyping() {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "Ask Halo"
        alert.informativeText = "Halo will look at the screen under your pointer."
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 360, height: 24))
        alert.accessoryView = field
        alert.addButton(withTitle: "Ask")
        alert.addButton(withTitle: "Cancel")
        alert.window.initialFirstResponder = field
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        let text = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        clearAll()
        activeScreen = ScreenCapture.activeScreen()
        let screen = activeScreen
        // Give the alert time to disappear before capturing.
        screenshotTask = Task {
            try? await Task.sleep(nanoseconds: 300_000_000)
            return try? await ScreenCapture.capture(screen: screen)
        }
        ask(text)
    }

    // MARK: Asking Claude

    private func ask(_ question: String) {
        guard let key = KeyStore.apiKey() else {
            fail("Add your Anthropic API key from the Halo menu first.")
            promptForAPIKey()
            return
        }
        let agent = ClaudeAgent(apiKey: key)
        let screen = activeScreen
        hud.show("“\(question)” — thinking…", mode: .thinking, on: screen)
        setStatus("Thinking…")
        busy = true
        let shotTask = screenshotTask
        currentTask = Task {
            let shot = await shotTask?.value
            if let shot { overlay.prepare(screen: shot.screen, imageSize: shot.size) }
            do {
                let answer = try await agent.ask(question, screenshot: shot) { [weak self] name, input in
                    await self?.runTool(name: name, input: input) ?? "Halo is not running."
                }
                guard !Task.isCancelled else { return }
                hud.show(answer, mode: .answer, on: screen)
                speak(answer)
                hud.hide(after: max(5, Double(answer.count) / 14))
                setStatus("Ready — hold ⌥ Space and speak")
            } catch {
                if !Task.isCancelled { fail(error.localizedDescription) }
            }
            busy = false
        }
    }

    private func runTool(name: String, input: [String: Any]) async -> String {
        switch name {
        case "show_panel":
            let title = input["title"] as? String ?? "Halo"
            let html = input["html"] as? String ?? ""
            panel.show(title: title, html: html, on: activeScreen)
            hud.show("Building “\(title)”…", mode: .thinking, on: activeScreen)
            return "The panel is now showing on the user's screen."
        case "point_at":
            guard let x = (input["x"] as? NSNumber)?.doubleValue, let y = (input["y"] as? NSNumber)?.doubleValue else {
                return "x and y must be numbers."
            }
            overlay.pointAt(x: x, y: y, label: input["label"] as? String ?? "")
            armEscape()
            return "Pointer shown."
        case "draw_on_screen":
            overlay.draw(svg: input["svg"] as? String ?? "")
            armEscape()
            return "Drawing shown on the user's screen."
        default:
            return "Unknown tool \(name)."
        }
    }

    private func speak(_ text: String) {
        guard UserDefaults.standard.object(forKey: "HaloSpeak") as? Bool ?? true else { return }
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = 0.52
        synth.speak(utterance)
    }

    private func fail(_ message: String) {
        busy = false
        hud.show(message, mode: .error, on: activeScreen)
        hud.hide(after: 6)
        setStatus(message)
    }

    // MARK: Clearing

    /// Esc clears drawings while they are on screen; the key is only grabbed during that time.
    private func armEscape() {
        guard escKey == nil else { return }
        escKey = HotKey(keyCode: UInt32(kVK_Escape), modifiers: 0) { [weak self] pressed in
            if pressed { MainActor.assumeIsolated { self?.clearAll() } }
        }
    }

    @objc private func clearAll() {
        overlay.clear()
        escKey?.unregister()
        escKey = nil
    }

    // MARK: Settings

    @objc private func promptForAPIKey() {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "Anthropic API key"
        alert.informativeText = "Halo uses Claude to answer. Create a key at console.anthropic.com → API Keys. It's stored in your macOS Keychain."
        let field = NSSecureTextField(frame: NSRect(x: 0, y: 0, width: 360, height: 24))
        field.placeholderString = "sk-ant-…"
        alert.accessoryView = field
        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Cancel")
        alert.window.initialFirstResponder = field
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        let key = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { return }
        setStatus(KeyStore.setAPIKey(key) ? "API key saved — hold ⌥ Space and speak" : "Couldn't save the key to the Keychain")
    }

    @objc private func openPrivacy() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")!)
    }
}
