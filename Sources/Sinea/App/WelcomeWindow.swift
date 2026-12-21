import SwiftUI

final class WelcomeWindow: NSObject, NSWindowDelegate {
    private static let seenKey = "hasSeenWelcome"

    private var window: NSWindow?
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var hasBeenSeen: Bool {
        defaults.bool(forKey: Self.seenKey)
    }

    func showIfNeeded(settings: SettingsStore, permissions: PermissionCenter) {
        guard !hasBeenSeen else { return }
        show(settings: settings, permissions: permissions)
    }

    func show(settings: SettingsStore, permissions: PermissionCenter) {
        NSApp.activate()
        if let window {
            window.makeKeyAndOrderFront(nil)
            return
        }
        let window = NSWindow(contentRect: .zero, styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: false)
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.contentView = NSHostingView(
            rootView: WelcomeView(settings: settings, permissions: permissions) { [weak self] launchesAtLogin in
                if launchesAtLogin != permissions.launchesAtLogin { permissions.setLaunchesAtLogin(launchesAtLogin) }
                self?.window?.close()
            })
        window.center()
        self.window = window
        window.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        defaults.set(true, forKey: Self.seenKey)
        window = nil
    }
}
