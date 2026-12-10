import AppKit
import AVFoundation
import Speech

/// `Halo --selftest [--live]`: checks the pieces Halo needs without opening any UI.
enum SelfTest {
    static func run(live: Bool) {
        var failures = 0
        func check(_ name: String, _ ok: Bool, _ detail: String = "") {
            print("\(ok ? "PASS" : "FAIL")  \(name)\(detail.isEmpty ? "" : " — \(detail)")")
            if !ok { failures += 1 }
        }
        func info(_ name: String, _ detail: String) { print("INFO  \(name) — \(detail)") }

        // Image sizing must match the API's own rule, or pointer coordinates drift.
        let a = ImageSizing.resizedSize(width: 1920, height: 1080, maxEdge: 1568, maxTokens: 1568)
        check("image sizing (standard tier 1920×1080 → 1456×819)", a == (1456, 819), "\(a)")
        let b = ImageSizing.resizedSize(width: 1075, height: 1520, maxEdge: 1568, maxTokens: 1568)
        check("image sizing (standard tier 1075×1520 → 924×1307)", b == (924, 1307), "\(b)")
        let c = ImageSizing.resizedSize(width: 1512, height: 982)
        check("image sizing (high-res tier 1512×982 fits)", c.width * c.height > 0 && ((c.width + 27) / 28) * ((c.height + 27) / 28) <= 4784, "\(c)")

        // Tool definitions serialize to valid JSON.
        check("tool definitions encode as JSON", JSONSerialization.isValidJSONObject(ClaudeAgent.tools))

        info("screen recording permission", ScreenCapture.hasPermission ? "granted" : "not granted yet (Halo asks on first launch)")
        let speechStatus = SFSpeechRecognizer.authorizationStatus()
        info("speech recognition permission", ["notDetermined", "denied", "restricted", "authorized"][speechStatus.rawValue])
        info("microphone permission", ["notDetermined", "restricted", "denied", "authorized"][AVCaptureDevice.authorizationStatus(for: .audio).rawValue])
        info("speech recognizer", SFSpeechRecognizer()?.isAvailable == true ? "available (\(Locale.current.identifier))" : "unavailable")

        let key = KeyStore.apiKey()
        info("Anthropic API key", key == nil ? "not set (use the menu bar item → Set Anthropic API Key…)" : "found")

        if live, let key {
            let sem = DispatchSemaphore(value: 0)
            Task.detached {
                do {
                    let reply = try await ClaudeAgent(apiKey: key).ping()
                    check("live Claude API call", reply.lowercased().contains("pong"), reply)
                } catch {
                    check("live Claude API call", false, error.localizedDescription)
                }
                sem.signal()
            }
            sem.wait()
        }
        print(failures == 0 ? "\nAll checks passed." : "\n\(failures) check(s) failed.")
        exit(failures == 0 ? 0 : 1)
    }
}
