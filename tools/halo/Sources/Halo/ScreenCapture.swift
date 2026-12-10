import AppKit
import ScreenCaptureKit

struct Screenshot {
    /// JPEG bytes at the size Claude will see (no server-side resize, so coordinates map 1:1).
    let jpeg: Data
    /// Size of the image sent to Claude, in pixels.
    let size: CGSize
    /// The screen the image was taken of.
    let screen: NSScreen
}

enum ScreenCapture {
    static var hasPermission: Bool { CGPreflightScreenCaptureAccess() }

    @discardableResult
    static func requestPermission() -> Bool { CGRequestScreenCaptureAccess() }

    /// The screen under the mouse pointer.
    static func activeScreen() -> NSScreen {
        let mouse = NSEvent.mouseLocation
        return NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) } ?? NSScreen.main ?? NSScreen.screens[0]
    }

    static func capture(screen: NSScreen) async throws -> Screenshot {
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        let screenID = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID
        guard let display = content.displays.first(where: { $0.displayID == screenID }) ?? content.displays.first else {
            throw NSError(domain: "Halo", code: 2, userInfo: [NSLocalizedDescriptionKey: "No display found to capture."])
        }
        // Leave Halo's own overlays out of the picture.
        let ownApps = content.applications.filter { $0.processID == ProcessInfo.processInfo.processIdentifier }
        let filter = SCContentFilter(display: display, excludingApplications: ownApps, exceptingWindows: [])

        // Capture straight at the size Claude processes images at, keeping the screen's aspect ratio.
        let target = ImageSizing.resizedSize(width: Int(screen.frame.width), height: Int(screen.frame.height))
        let config = SCStreamConfiguration()
        config.width = target.width
        config.height = target.height
        config.showsCursor = true

        let cgImage = try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: config)
        let rep = NSBitmapImageRep(cgImage: cgImage)
        guard let jpeg = rep.representation(using: .jpeg, properties: [.compressionFactor: 0.8]) else {
            throw NSError(domain: "Halo", code: 3, userInfo: [NSLocalizedDescriptionKey: "Could not encode the screenshot."])
        }
        return Screenshot(jpeg: jpeg, size: CGSize(width: cgImage.width, height: cgImage.height), screen: screen)
    }
}

enum ImageSizing {
    /// High-resolution vision tier (Claude 4.7 and later): long edge ≤ 2576 px, ≤ 4784 visual tokens of 28×28 px.
    static let maxEdge = 2576
    static let maxTokens = 4784

    /// The largest aspect-preserving size Claude processes without resizing (ported from the API's own rule).
    static func resizedSize(width: Int, height: Int, maxEdge: Int = maxEdge, maxTokens: Int = maxTokens) -> (width: Int, height: Int) {
        func ceil28(_ v: Int) -> Int { (v + 27) / 28 }
        func fits(_ w: Int, _ h: Int) -> Bool {
            ceil28(w) * 28 <= maxEdge && ceil28(h) * 28 <= maxEdge && ceil28(w) * ceil28(h) <= maxTokens
        }
        if fits(width, height) { return (width, height) }
        if height > width {
            let r = resizedSize(width: height, height: width, maxEdge: maxEdge, maxTokens: maxTokens)
            return (r.height, r.width)
        }
        let aspect = Double(width) / Double(height)
        var lo = 1, hi = width
        func h(for w: Int) -> Int { max(Int((Double(w) / aspect).rounded(.toNearestOrEven)), 1) }
        while lo + 1 < hi {
            let mid = (lo + hi) / 2
            if fits(mid, h(for: mid)) { lo = mid } else { hi = mid }
        }
        return (lo, h(for: lo))
    }
}
