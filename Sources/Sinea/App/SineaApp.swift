import SwiftUI

@main
struct SineaApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        @Bindable var settings = appDelegate.environment.settings
        MenuBarExtra(isInserted: $settings.showsMenuBarItem) {
            MenuBarContent(environment: appDelegate.environment)
        } label: {
            Image(nsImage: appDelegate.environment.menuBarIcon.image(isPaused: appDelegate.environment.overlay.isPaused))
        }
        Settings {
            SettingsView(
                settings: appDelegate.environment.settings,
                history: appDelegate.environment.history,
                hotKey: appDelegate.environment.hotKey,
                permissions: appDelegate.environment.permissions,
                data: appDelegate.environment.data,
                showWelcome: appDelegate.environment.showWelcome,
                openHub: appDelegate.environment.openHub,
                notify: { appDelegate.environment.overlay.post($0) },
                eraseEverything: appDelegate.environment.eraseEverything
            )
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    let environment: AppEnvironment

    override init() {
        LegacyMigration.run()
        environment = AppEnvironment()
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        environment.start()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        environment.openHub()
        return false
    }

    func applicationWillTerminate(_ notification: Notification) {
        environment.flushWrites()
    }
}

private struct MenuBarContent: View {
    let environment: AppEnvironment
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        MenuItemsView(items: environment.menuItems(surface: .menuBar) { openSettings() })
    }
}
