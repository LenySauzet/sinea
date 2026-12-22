import SwiftUI

@main
struct SineaApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    init() {
        _ = SineaApplication.shared
    }

    var body: some Scene {
        @Bindable var settings = appDelegate.environment.settings
        MenuBarExtra(isInserted: $settings.showsMenuBarItem) {
            MenuBarContent(environment: appDelegate.environment)
        } label: {
            Image(nsImage: appDelegate.environment.menuBarImage)
        }
        .commands {
            CommandGroup(replacing: .appSettings) {
                Button("Settings…") { appDelegate.environment.openSettings() }
                    .keyboardShortcut(",")
            }
            CommandGroup(before: .sidebar) {
                Button(appDelegate.environment.isHubSidebarCollapsed ? "Show Sidebar" : "Hide Sidebar") {
                    appDelegate.environment.toggleHubSidebar()
                }
                .keyboardShortcut("s", modifiers: [.control, .command])
            }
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

    var body: some View {
        MenuItemsView(items: environment.menuItems(surface: .menuBar))
    }
}
