import AppKit

final class DockPresence {
    private var observers: [any NSObjectProtocol] = []

    isolated deinit {
        observers.forEach(NotificationCenter.default.removeObserver)
    }

    static func policy(for windows: [NSWindow], excluding closing: ObjectIdentifier? = nil) -> NSApplication.ActivationPolicy {
        let showsWindow = windows.contains { window in
            ObjectIdentifier(window) != closing && !(window is NSPanel) && window.styleMask.contains(.titled)
                && (window.isVisible || window.isMiniaturized)
        }
        return showsWindow ? .regular : .accessory
    }

    func start() {
        guard observers.isEmpty else { return }
        let center = NotificationCenter.default
        observers = [
            center.addObserver(forName: NSWindow.didBecomeKeyNotification, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { Self.apply(excluding: nil) }
            },
            center.addObserver(forName: NSWindow.willCloseNotification, object: nil, queue: .main) { notification in
                let closing = (notification.object as? NSWindow).map(ObjectIdentifier.init)
                MainActor.assumeIsolated { Self.apply(excluding: closing) }
            },
        ]
    }

    private static func apply(excluding closing: ObjectIdentifier?) {
        let policy = policy(for: NSApp.windows, excluding: closing)
        guard NSApp.activationPolicy() != policy else { return }
        NSApp.setActivationPolicy(policy)
        if policy == .regular { NSApp.activate() }
    }
}
