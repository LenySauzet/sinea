import SwiftUI

final class WelcomeWindow {
    private static let seenKey = "hasSeenWelcome"

    private var window: NSWindow?

    func showIfNeeded(settings: SettingsStore) {
        guard !UserDefaults.standard.bool(forKey: Self.seenKey) else { return }
        let window = NSWindow(contentRect: .zero, styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: false)
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(
            rootView: WelcomeView(settings: settings) { [weak self] launchesAtLogin in
                if launchesAtLogin != settings.launchesAtLogin { settings.setLaunchesAtLogin(launchesAtLogin) }
                UserDefaults.standard.set(true, forKey: Self.seenKey)
                self?.window?.close()
                self?.window = nil
            })
        window.center()
        self.window = window
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }
}
