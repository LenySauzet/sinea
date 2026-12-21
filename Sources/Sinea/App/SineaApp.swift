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
                journals: [appDelegate.environment.traces, appDelegate.environment.sends, appDelegate.environment.flows]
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
        Button("Write   \(environment.settings.shortcut.title)") { environment.overlay.open() }
        if !environment.history.entries.isEmpty {
            Menu("Insert Again") {
                ForEach(environment.history.entries, id: \.self) { text in
                    Button(text.menuTitle) { environment.overlay.reinsert(text) }
                }
                Divider()
                Button("Clear History") { environment.history.clear() }
            }
        }
        Divider()
        Toggle(
            "Record Phrases",
            isOn: Binding(
                get: { environment.overlay.isRecordingPhrases },
                set: { _ in environment.overlay.toggleRecordingPhrases() }
            ))
        Button("Export Recordings…") { environment.overlay.exportRecordings() }
            .disabled(!environment.overlay.hasRecordings)
        Button("Settings…") {
            NSApp.activate()
            openSettings()
        }
        .keyboardShortcut(",")
        Button("Quit Sinea") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}
