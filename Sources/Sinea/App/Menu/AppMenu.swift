import SineaCore
import SwiftUI

struct AppMenu {
    enum Surface {
        case menuBar
        case pill
    }

    struct State {
        var isWidgetOpen = false
        var isPaused = false
        var shortcut: Shortcut? = .optionSpace
        var recentTexts: [String] = []
        var attention: Capability?
        var hotKeyFailed = false
        var today = ActivityTotals()
    }

    struct Actions {
        var toggleWidget: () -> Void = {}
        var togglePause: () -> Void = {}
        var fix: (Capability) -> Void = { _ in }
        var reinsert: (String) -> Void = { _ in }
        var clearHistory: () -> Void = {}
        var openSettings: (SettingsTab?) -> Void = { _ in }
        var quit: () -> Void = {}
        var openHub: (() -> Void)?
        var practice: (() -> Void)?
        var gestures: (() -> Void)?
        var help: (() -> Void)?
        var checkForUpdates: (() -> Void)?
    }

    struct Status {
        let message: String
        let fixTitle: String
        let fix: () -> Void
    }

    static let todayWordsThreshold = 50

    let state: State
    let actions: Actions
    var surface = Surface.menuBar

    var status: Status? {
        if state.attention == .pasting { return status(for: .pasting) }
        if state.hotKeyFailed, let shortcut = state.shortcut {
            return Status(message: "\(shortcut.title) isn’t working", fixTitle: "Choose Another Shortcut…") {
                actions.openSettings(.general)
            }
        }
        return state.attention.map(status(for:))
    }

    var todayLine: String? {
        guard state.today.words >= Self.todayWordsThreshold else { return nil }
        let words = "Today: \(DisplayFormat.words(state.today.words))"
        guard let rate = state.today.firstTryRate else { return words }
        return "\(words), \(DisplayFormat.percent(rate)) right first try"
    }

    var items: [MenuItem] {
        switch surface {
        case .menuBar: statusItems + todayItems + keyboardItems + [.divider("main-divider")] + windowItems + appItems
        case .pill: keyboardItems + [.divider("main-divider")] + windowItems + appItems
        }
    }

    private func status(for capability: Capability) -> Status {
        let fixTitle = capability == .trackpadContacts ? "Learn More…" : "Fix in Settings…"
        return Status(message: capability.problem, fixTitle: fixTitle) { actions.fix(capability) }
    }

    private var statusItems: [MenuItem] {
        guard let status else { return [] }
        return [
            MenuItem(
                id: "status", title: status.message, systemImage: Symbol.attention, tint: Palette.Signal.warning, isEnabled: false,
                kind: .note),
            MenuItem(id: "status-fix", title: status.fixTitle, kind: .action(status.fix)),
            .divider("status-divider"),
        ]
    }

    private var todayItems: [MenuItem] {
        guard let todayLine else { return [] }
        return [MenuItem(id: "today", title: todayLine, isEnabled: false, kind: .note), .divider("today-divider")]
    }

    private var keyboardItems: [MenuItem] {
        var items = [
            MenuItem(
                id: "write", title: state.isWidgetOpen ? "Close Keyboard" : "Open Keyboard", shortcut: state.shortcut?.keyboardShortcut,
                kind: .action(actions.toggleWidget))
        ]
        if surface == .menuBar {
            items.append(MenuItem(id: "pause", title: state.isPaused ? "Resume Sinea" : "Pause Sinea", kind: .action(actions.togglePause)))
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
                            MenuItem(id: "clear-history", title: "Clear Recent Texts", kind: .action(actions.clearHistory)),
                        ])
                ))
        }
        return items
    }

    private var windowItems: [MenuItem] {
        var items: [MenuItem] = []
        if let openHub = actions.openHub { items.append(MenuItem(id: "hub", title: "Open Sinea", kind: .action(openHub))) }
        guard surface == .menuBar else { return items }
        if let practice = actions.practice { items.append(MenuItem(id: "practice", title: "Practice", kind: .action(practice))) }
        if let gestures = actions.gestures { items.append(MenuItem(id: "gestures", title: "Gestures", kind: .action(gestures))) }
        return items.isEmpty ? [] : items + [.divider("windows-divider")]
    }

    private var appItems: [MenuItem] {
        var items = [
            MenuItem(
                id: "settings", title: "Settings…", shortcut: KeyboardShortcut(",", modifiers: .command),
                kind: .action { actions.openSettings(nil) })
        ]
        if surface == .menuBar, let help = actions.help { items.append(MenuItem(id: "help", title: "Sinea Help", kind: .action(help))) }
        if surface == .menuBar, let checkForUpdates = actions.checkForUpdates {
            items.append(MenuItem(id: "updates", title: "Check for Updates…", kind: .action(checkForUpdates)))
        }
        return items + [
            .divider("quit-divider"),
            MenuItem(id: "quit", title: "Quit Sinea", shortcut: KeyboardShortcut("q", modifiers: .command), kind: .action(actions.quit)),
        ]
    }
}
