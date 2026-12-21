import SineaCore
import SwiftUI
import Testing

@testable import Sinea

struct AppMenuTests {
    private func ids(_ state: AppMenu.State, _ actions: AppMenu.Actions = AppMenu.Actions(), surface: AppMenu.Surface = .menuBar)
        -> [String]
    {
        AppMenu(state: state, actions: actions, surface: surface).items.map(\.id)
    }

    private var windowActions: AppMenu.Actions {
        var actions = AppMenu.Actions()
        actions.openHub = {}
        actions.practice = {}
        actions.gestures = {}
        actions.help = {}
        return actions
    }

    @Test func showsTheEssentialItemsInOrder() {
        #expect(ids(AppMenu.State()) == ["write", "pause", "main-divider", "settings", "quit-divider", "quit"])
        #expect(
            ids(AppMenu.State(), windowActions)
                == [
                    "write", "pause", "main-divider", "hub", "practice", "gestures", "windows-divider", "settings", "help", "quit-divider",
                    "quit",
                ])
    }

    @Test func addsOptionalItemsOnlyWhenTheyHaveSomethingToShow() {
        var state = AppMenu.State(
            recentTexts: ["Bonjour"], attention: .pasting, today: ActivityTotals(words: AppMenu.todayWordsThreshold))
        let items = ids(state)
        #expect(items.prefix(7) == ["status", "status-fix", "status-divider", "today", "today-divider", "write", "pause"])
        #expect(items.contains("insert-again"))
        state.today.words = AppMenu.todayWordsThreshold - 1
        #expect(!ids(state).contains("today"))
    }

    @Test func thePillMenuLeavesOutStatusTodayPauseAndSections() {
        let state = AppMenu.State(recentTexts: ["Bonjour"], attention: .pasting, today: ActivityTotals(words: 500))
        #expect(
            ids(state, windowActions, surface: .pill) == [
                "write", "insert-again", "main-divider", "hub", "settings", "quit-divider", "quit",
            ])
    }

    @Test func theTodayLineAddsAccuracyOnlyWithEnoughTracedWords() {
        var totals = ActivityTotals(words: 412, tracedWords: 10)
        #expect(AppMenu(state: AppMenu.State(today: totals), actions: AppMenu.Actions()).todayLine == "Today: 412 words")
        totals.tracedWords = 100
        totals.correctedWords = 4
        #expect(
            AppMenu(state: AppMenu.State(today: totals), actions: AppMenu.Actions()).todayLine == "Today: 412 words, 96% right first try")
    }

    @Test func theStatusLineFixesTheProblemItNames() {
        var fixed: Capability?
        var openedTab: SettingsTab?
        var actions = AppMenu.Actions()
        actions.fix = { fixed = $0 }
        actions.openSettings = { openedTab = $0 }
        let permission = AppMenu(state: AppMenu.State(attention: .pasting, hotKeyFailed: true), actions: actions)
        #expect(permission.status?.message == "Sinea can’t type into apps")
        #expect(permission.status?.fixTitle == "Fix in Settings…")
        permission.status?.fix()
        #expect(fixed == .pasting)
        let trackpad = AppMenu(state: AppMenu.State(attention: .trackpadContacts), actions: actions)
        #expect(trackpad.status?.fixTitle == "Learn More…")
        let hotKey = AppMenu(state: AppMenu.State(hotKeyFailed: true), actions: actions)
        #expect(hotKey.status?.message == "⌥ Space isn’t working")
        #expect(hotKey.status?.fixTitle == "Choose Another Shortcut…")
        hotKey.status?.fix()
        #expect(openedTab == .general)
    }

    @Test func theKeyboardItemCarriesTheRealShortcut() {
        let write = AppMenu(state: AppMenu.State(shortcut: Shortcut(legacy: "shiftCommandSpace")), actions: AppMenu.Actions()).items.first
        #expect(write?.title == "Open Keyboard")
        #expect(write?.shortcut?.key == .space)
        #expect(write?.shortcut?.modifiers == [.shift, .command])
        let close = AppMenu(state: AppMenu.State(isWidgetOpen: true), actions: AppMenu.Actions()).items.first
        #expect(close?.title == "Close Keyboard")
    }

    @Test func pauseTogglesBetweenPauseAndResume() {
        var toggled = 0
        var actions = AppMenu.Actions()
        actions.togglePause = { toggled += 1 }
        let running = AppMenu(state: AppMenu.State(), actions: actions).items.first { $0.id == "pause" }
        #expect(running?.title == "Pause Sinea")
        if case .action(let perform) = running?.kind { perform() }
        #expect(toggled == 1)
        let paused = AppMenu(state: AppMenu.State(isPaused: true), actions: actions).items.first { $0.id == "pause" }
        #expect(paused?.title == "Resume Sinea")
    }

    @Test func theStatusFollowsTheSpecifiedPriority() {
        let actions = AppMenu.Actions()
        #expect(
            AppMenu(state: AppMenu.State(attention: .pasting, hotKeyFailed: true), actions: actions).status?.fixTitle == "Fix in Settings…")
        let trackpadAndShortcut = AppMenu(state: AppMenu.State(attention: .trackpadContacts, hotKeyFailed: true), actions: actions)
        #expect(trackpadAndShortcut.status?.message == "⌥ Space isn’t working")
        #expect(
            AppMenu(state: AppMenu.State(attention: .trackpadContacts), actions: actions).status?.message
                == "Trackpad gestures aren’t available")
        #expect(AppMenu(state: AppMenu.State(shortcut: nil, hotKeyFailed: true), actions: actions).status == nil)
    }

    @Test func theStatusLineCarriesAColouredWarningSymbol() {
        let status = AppMenu(state: AppMenu.State(attention: .pasting), actions: AppMenu.Actions()).items.first
        #expect(status?.systemImage == Symbol.attention)
        #expect(status?.tint != nil)
        #expect(status?.image?.isTemplate == false)
        let plain = MenuItem(id: "plain", systemImage: Symbol.attention, kind: .note)
        #expect(plain.image?.isTemplate == true)
    }

    @Test func withoutAShortcutTheKeyboardItemHasNoKeyEquivalent() {
        let write = AppMenu(state: AppMenu.State(shortcut: nil), actions: AppMenu.Actions()).items.first
        #expect(write?.shortcut == nil)
    }
}
