import SwiftUI

struct AppMenu {
    struct State {
        var isWidgetOpen = false
        var shortcut = Shortcut.optionSpace
        var recentTexts: [String] = []
        var isRecordingPhrases = false
        var hasRecordings = false
        var attention: Capability?
        var hotKeyFailed = false
        var wordsToday = 0
    }

    struct Actions {
        var toggleWidget: () -> Void = {}
        var fix: (Capability) -> Void = { _ in }
        var reinsert: (String) -> Void = { _ in }
        var clearHistory: () -> Void = {}
        var toggleRecordingPhrases: () -> Void = {}
        var exportRecordings: () -> Void = {}
        var openSettings: () -> Void = {}
        var showWelcome: () -> Void = {}
        var quit: () -> Void = {}
        var openHub: (() -> Void)?
        var practice: (() -> Void)?
        var help: (() -> Void)?
    }

    struct Status {
        let message: String
        let fix: () -> Void
    }

    static let wordsTodayThreshold = 20

    let state: State
    let actions: Actions

    var status: Status? {
        if let capability = state.attention {
            return Status(message: capability.problem) { actions.fix(capability) }
        }
        if state.hotKeyFailed {
            return Status(message: "\(state.shortcut.title) is used by another app", fix: actions.openSettings)
        }
        return nil
    }

    var items: [MenuItem] {
        var items: [MenuItem] = []
        if let status {
            items += [
                MenuItem(
                    id: "status", title: "\(status.message) · Fix…", systemImage: "exclamationmark.triangle", kind: .action(status.fix)),
                .divider("status-divider"),
            ]
        }
        items.append(
            MenuItem(
                id: "write", title: state.isWidgetOpen ? "Hide Keyboard" : "Write", shortcut: state.shortcut.keyboardShortcut,
                kind: .action(actions.toggleWidget)))
        if state.wordsToday >= Self.wordsTodayThreshold {
            items.append(MenuItem(id: "today", title: "\(state.wordsToday.formatted()) words today", isEnabled: false, kind: .note))
        }
        if !state.recentTexts.isEmpty {
            let recent = state.recentTexts.enumerated().map { index, text in
                MenuItem(id: "recent-\(index)", title: text.menuTitle, kind: .action { actions.reinsert(text) })
            }
            items.append(
                MenuItem(
                    id: "insert-again", title: "Insert Again",
                    kind: .submenu(
                        recent + [
                            .divider("recent-divider"),
                            MenuItem(id: "clear-history", title: "Clear History", kind: .action(actions.clearHistory)),
                        ])
                ))
        }
        items.append(.divider("main-divider"))
        if let openHub = actions.openHub { items.append(MenuItem(id: "hub", title: "Open Sinea", kind: .action(openHub))) }
        if let practice = actions.practice { items.append(MenuItem(id: "practice", title: "Practice", kind: .action(practice))) }
        items += [
            MenuItem(
                id: "record-phrases", title: "Record Phrases", kind: .toggle(isOn: state.isRecordingPhrases, actions.toggleRecordingPhrases)
            ),
            MenuItem(
                id: "export-recordings", title: "Export Recordings…", isEnabled: state.hasRecordings,
                kind: .action(actions.exportRecordings)),
            .divider("settings-divider"),
            MenuItem(
                id: "settings", title: "Settings…", shortcut: KeyboardShortcut(",", modifiers: .command),
                kind: .action(actions.openSettings)),
            MenuItem(id: "welcome", title: "Show Welcome", kind: .action(actions.showWelcome)),
        ]
        if let help = actions.help { items.append(MenuItem(id: "help", title: "Sinea Help", kind: .action(help))) }
        items += [
            .divider("quit-divider"),
            MenuItem(id: "quit", title: "Quit Sinea", shortcut: KeyboardShortcut("q", modifiers: .command), kind: .action(actions.quit)),
        ]
        return items
    }
}
