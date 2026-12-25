import SwiftUI

struct SineaMenu {
    struct State {
        var firstName: String?
        var totalWords = 0
        var canCheckForUpdates = true
    }

    struct Actions {
        var whatsNew: () -> Void = {}
        var sendFeedback: (() -> Void)?
        var checkForUpdates: (() -> Void)?
        var exportData: () -> Void = {}
        var quit: () -> Void = {}
    }

    let state: State
    let actions: Actions

    var items: [MenuItem] {
        var about = [MenuItem(id: "whats-new", title: "What’s New", systemImage: "sparkles", kind: .action(actions.whatsNew))]
        if let sendFeedback = actions.sendFeedback {
            about.append(MenuItem(id: "feedback", title: "Send Feedback…", systemImage: "envelope", kind: .action(sendFeedback)))
        }
        if let checkForUpdates = actions.checkForUpdates {
            about.append(
                MenuItem(
                    id: "updates", title: "Check for Updates…", systemImage: "arrow.down.circle", isEnabled: state.canCheckForUpdates,
                    kind: .action(checkForUpdates)))
        }
        return [header, .divider("header-divider")] + about + [
            .divider("about-divider"),
            MenuItem(id: "export", title: "Export My Data…", systemImage: "square.and.arrow.up", kind: .action(actions.exportData)),
            .divider("quit-divider"),
            MenuItem(id: "quit", title: "Quit Sinea", shortcut: KeyboardShortcut("q", modifiers: .command), kind: .action(actions.quit)),
        ]
    }

    private var header: MenuItem {
        MenuItem(
            id: "header", title: state.firstName ?? "Sinea",
            subtitle: state.totalWords > 0 ? "\(DisplayFormat.words(state.totalWords)) written" : "No words written yet", kind: .note)
    }
}
