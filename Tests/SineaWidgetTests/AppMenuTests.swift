import SwiftUI
import Testing

@testable import Sinea

struct AppMenuTests {
    private func ids(_ state: AppMenu.State, _ actions: AppMenu.Actions = AppMenu.Actions()) -> [String] {
        AppMenu(state: state, actions: actions).items.map(\.id)
    }

    @Test func showsTheEssentialItemsInOrder() {
        #expect(
            ids(AppMenu.State())
                == [
                    "write", "main-divider", "record-phrases", "export-recordings", "settings-divider", "settings", "welcome",
                    "quit-divider", "quit",
                ])
    }

    @Test func addsOptionalItemsOnlyWhenTheyHaveSomethingToShow() {
        var state = AppMenu.State(recentTexts: ["Bonjour"], attention: .pasting, wordsToday: AppMenu.wordsTodayThreshold)
        var actions = AppMenu.Actions()
        actions.openHub = {}
        actions.practice = {}
        actions.help = {}
        let items = ids(state, actions)
        #expect(items.prefix(5) == ["status", "status-divider", "write", "today", "insert-again"])
        #expect(items.contains("hub") && items.contains("practice") && items.contains("help"))
        state.wordsToday = AppMenu.wordsTodayThreshold - 1
        #expect(!ids(state).contains("today"))
    }

    @Test func theStatusLineFixesTheProblemItNames() {
        var fixed: Capability?
        var settingsOpened = false
        var actions = AppMenu.Actions()
        actions.fix = { fixed = $0 }
        actions.openSettings = { settingsOpened = true }
        let permission = AppMenu(state: AppMenu.State(attention: .pasting, hotKeyFailed: true), actions: actions)
        #expect(permission.status?.message == "Sinea can’t type into apps")
        permission.status?.fix()
        #expect(fixed == .pasting)
        let hotKey = AppMenu(state: AppMenu.State(hotKeyFailed: true), actions: actions)
        #expect(hotKey.status?.message == "⌥ Space is used by another app")
        hotKey.status?.fix()
        #expect(settingsOpened)
    }

    @Test func theWriteItemCarriesTheRealShortcut() {
        let write = AppMenu(state: AppMenu.State(shortcut: .shiftCommandSpace), actions: AppMenu.Actions()).items.first
        #expect(write?.title == "Write")
        #expect(write?.shortcut?.key == .space)
        #expect(write?.shortcut?.modifiers == [.shift, .command])
        let hide = AppMenu(state: AppMenu.State(isWidgetOpen: true), actions: AppMenu.Actions()).items.first
        #expect(hide?.title == "Hide Keyboard")
    }
}
