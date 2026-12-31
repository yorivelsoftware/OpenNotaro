import AppKit
import SwiftUI

private struct CloseRecordWindow: EnvironmentKey {
    static let defaultValue: () -> Void = {}
}

extension EnvironmentValues {
    var closeRecordWindow: () -> Void {
        get { self[CloseRecordWindow.self] }
        set { self[CloseRecordWindow.self] = newValue }
    }
}

final class RecordWindows: NSObject, NSWindowDelegate {
    private var windows: [String: NSWindow] = [:]

    @discardableResult
    func open<Content: View>(_ key: String, title: String,
                             size: NSSize = NSSize(width: 746, height: 565),
                             resizable: Bool = true, @ViewBuilder content: () -> Content) -> NSWindow {
        if let window = windows[key] {
            window.makeKeyAndOrderFront(nil)
            return window
        }
        let style: NSWindow.StyleMask = resizable
            ? [.titled, .closable, .miniaturizable, .resizable] : [.titled, .closable]
        let window = NSWindow(contentRect: NSRect(origin: .zero, size: size),
                              styleMask: style, backing: .buffered, defer: false)
        window.title = title
        window.delegate = self
        window.isReleasedWhenClosed = false
        window.contentMinSize = resizable ? NSSize(width: min(size.width, 620), height: min(size.height, 440)) : size
        window.backgroundColor = NSColor(Palette.panel)
        window.identifier = NSUserInterfaceItemIdentifier(key)
        window.contentViewController = NSHostingController(rootView: content()
            .environment(\.closeRecordWindow, { [weak window] in window?.close() })
            .preferredColorScheme(.light))
        window.setContentSize(size)
        windows[key] = window
        window.center()
        if windows.count > 1 {
            let frame = window.frame
            let offset = CGFloat((windows.count - 1) % 6) * 22
            window.setFrameOrigin(NSPoint(x: frame.minX + offset, y: frame.minY - offset))
        }
        window.makeKeyAndOrderFront(nil)
        return window
    }

    func windowWillClose(_ notification: Notification) {
        guard let window = notification.object as? NSWindow, let key = window.identifier?.rawValue else { return }
        windows.removeValue(forKey: key)
    }
}
