import AppKit
import WebKit

private func transparentWebView(frame: NSRect) -> WKWebView {
    let web = WKWebView(frame: frame, configuration: WKWebViewConfiguration())
    web.setValue(false, forKey: "drawsBackground")
    web.autoresizingMask = [.width, .height]
    return web
}

private func escapeHTML(_ s: String) -> String {
    s.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;")
        .replacingOccurrences(of: ">", with: "&gt;").replacingOccurrences(of: "\"", with: "&quot;")
}

/// A click-through, transparent layer over one screen where Claude points and draws.
@MainActor
final class ScreenOverlay {
    private var window: NSPanel?
    private var web: WKWebView?
    private var elements: [String] = []
    private var viewBox = CGSize(width: 1, height: 1)

    var isVisible: Bool { window?.isVisible ?? false }

    func prepare(screen: NSScreen, imageSize: CGSize) {
        clear()
        viewBox = imageSize
        let panel = NSPanel(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.setFrame(screen.frame, display: false)
        panel.level = .screenSaver
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        let web = transparentWebView(frame: NSRect(origin: .zero, size: screen.frame.size))
        panel.contentView = web
        window = panel
        self.web = web
    }

    func pointAt(x: Double, y: Double, label: String) {
        let lx = min(x + 34, viewBox.width - 260)
        let el = """
        <g class="ptr"><circle cx="\(x)" cy="\(y)" r="26" fill="none" stroke="#4cc9f0" stroke-width="5"><animate attributeName="r" values="18;34;18" dur="1.4s" repeatCount="indefinite"/></circle>
        <circle cx="\(x)" cy="\(y)" r="7" fill="#4cc9f0"/>
        <text x="\(lx)" y="\(y - 30)" class="lbl">\(escapeHTML(label))</text></g>
        """
        add(el)
    }

    func draw(svg: String) { add(svg) }

    private func add(_ element: String) {
        elements.append(element)
        render()
        window?.orderFrontRegardless()
    }

    private func render() {
        let html = """
        <!doctype html><html><head><style>
        html,body{margin:0;height:100%;background:transparent;overflow:hidden}
        svg{position:absolute;inset:0;width:100%;height:100%}
        svg *{filter:drop-shadow(0 0 3px rgba(0,0,0,.85))}
        .lbl{font:600 26px -apple-system,sans-serif;fill:#fff;paint-order:stroke;stroke:#0b1d2a;stroke-width:6px}
        text{font-family:-apple-system,sans-serif}
        </style></head><body>
        <svg viewBox="0 0 \(Int(viewBox.width)) \(Int(viewBox.height))" preserveAspectRatio="none" xmlns="http://www.w3.org/2000/svg">
        \(elements.joined(separator: "\n"))
        </svg></body></html>
        """
        web?.loadHTMLString(html, baseURL: nil)
    }

    func clear() {
        elements = []
        window?.orderOut(nil)
        window = nil
        web = nil
    }
}

/// A floating, resizable window that renders the HTML Claude builds (dashboards, explanations).
@MainActor
final class AnswerPanel: NSObject, NSWindowDelegate {
    private var window: NSPanel?
    private var web: WKWebView?

    var isVisible: Bool { window?.isVisible ?? false }

    func show(title: String, html: String, on screen: NSScreen) {
        if window == nil {
            let size = NSSize(width: min(880, screen.visibleFrame.width * 0.55), height: min(720, screen.visibleFrame.height * 0.8))
            let origin = NSPoint(x: screen.visibleFrame.maxX - size.width - 24, y: screen.visibleFrame.maxY - size.height - 24)
            let panel = NSPanel(contentRect: NSRect(origin: origin, size: size),
                                styleMask: [.titled, .closable, .resizable, .utilityWindow, .fullSizeContentView],
                                backing: .buffered, defer: false)
            panel.level = .floating
            panel.isReleasedWhenClosed = false
            panel.titlebarAppearsTransparent = true
            panel.backgroundColor = NSColor(red: 0.07, green: 0.08, blue: 0.11, alpha: 1)
            panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
            panel.delegate = self
            let web = WKWebView(frame: panel.contentView!.bounds, configuration: WKWebViewConfiguration())
            web.autoresizingMask = [.width, .height]
            panel.contentView = web
            window = panel
            self.web = web
        }
        window?.title = title
        web?.loadHTMLString(Self.wrap(html), baseURL: URL(string: "https://halo.local/"))
        window?.orderFrontRegardless()
    }

    func close() { window?.orderOut(nil) }

    func windowWillClose(_ notification: Notification) {}

    /// Claude is asked for a full document; wrap fragments so they still look right.
    private static func wrap(_ html: String) -> String {
        if html.range(of: "<html", options: .caseInsensitive) != nil { return html }
        return """
        <!doctype html><html><head><meta charset="utf-8"><style>
        body{background:#12141c;color:#e8eaf0;font:15px/1.5 -apple-system,sans-serif;padding:28px 32px}
        a{color:#4cc9f0} table{border-collapse:collapse;width:100%} td,th{border-bottom:1px solid #2a2f3d;padding:8px;text-align:left}
        </style></head><body>\(html)</body></html>
        """
    }
}

/// The small caption bubble at the bottom of the screen: listening state, transcript, and the spoken answer.
@MainActor
final class CaptionHUD {
    private var window: NSPanel?
    private let label = NSTextField(wrappingLabelWithString: "")
    private let dot = NSView()
    private var hideWork: DispatchWorkItem?

    enum Mode { case listening, thinking, answer, error }

    func show(_ text: String, mode: Mode, on screen: NSScreen) {
        hideWork?.cancel()
        if window == nil { build() }
        guard let window else { return }
        label.stringValue = text
        let color: NSColor = switch mode {
        case .listening: .systemRed
        case .thinking: .systemBlue
        case .answer: .systemGreen
        case .error: .systemOrange
        }
        dot.layer?.backgroundColor = color.cgColor

        let maxWidth: CGFloat = 640
        let textSize = label.sizeThatFits(NSSize(width: maxWidth - 64, height: 400))
        let size = NSSize(width: max(220, min(maxWidth, textSize.width + 64)), height: min(240, textSize.height + 28))
        let frame = NSRect(x: screen.visibleFrame.midX - size.width / 2, y: screen.visibleFrame.minY + 40, width: size.width, height: size.height)
        window.setFrame(frame, display: true)
        window.orderFrontRegardless()
    }

    func hide(after seconds: Double = 0) {
        hideWork?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.window?.orderOut(nil) }
        hideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
    }

    private func build() {
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 300, height: 48), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.level = .statusBar
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.ignoresMouseEvents = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        let blur = NSVisualEffectView()
        blur.material = .hudWindow
        blur.state = .active
        blur.wantsLayer = true
        blur.layer?.cornerRadius = 16
        blur.layer?.masksToBounds = true
        blur.autoresizingMask = [.width, .height]

        dot.wantsLayer = true
        dot.layer?.cornerRadius = 5
        dot.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 15, weight: .medium)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        blur.addSubview(dot)
        blur.addSubview(label)
        NSLayoutConstraint.activate([
            dot.widthAnchor.constraint(equalToConstant: 10), dot.heightAnchor.constraint(equalToConstant: 10),
            dot.leadingAnchor.constraint(equalTo: blur.leadingAnchor, constant: 18),
            dot.centerYAnchor.constraint(equalTo: blur.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: dot.trailingAnchor, constant: 12),
            label.trailingAnchor.constraint(equalTo: blur.trailingAnchor, constant: -18),
            label.centerYAnchor.constraint(equalTo: blur.centerYAnchor),
        ])
        panel.contentView = blur
        window = panel
    }
}
