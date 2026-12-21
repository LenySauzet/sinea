import SwiftUI

@main
struct SineaApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra("Sinea", systemImage: "keyboard") {
            MenuBarContent(environment: appDelegate.environment)
        }
        Settings {
            SettingsView(
                settings: appDelegate.environment.settings,
                stats: appDelegate.environment.stats,
                history: appDelegate.environment.history,
                hotKey: appDelegate.environment.hotKey,
                permissions: appDelegate.environment.permissions,
                data: appDelegate.environment.data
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

    func applicationWillTerminate(_ notification: Notification) {
        environment.flushWrites()
    }
}

private struct MenuBarContent: View {
    let environment: AppEnvironment
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        MenuItemsView(
            items: environment.menuItems {
                NSApp.activate()
                openSettings()
            })
    }
}
