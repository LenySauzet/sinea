import SwiftUI
import Testing

@testable import Sinea

struct SineaMenuTests {
    @Test func listsTheEssentialsAndHidesWhatIsNotConfigured() {
        let menu = SineaMenu(state: SineaMenu.State(firstName: "Léa", totalWords: 12_400), actions: SineaMenu.Actions())
        #expect(
            menu.items.map(\.id) == [
                "header", "header-divider", "whats-new", "about-divider", "export", "data-divider", "pause", "keyboard", "quit-divider",
                "quit",
            ])
        #expect(menu.items[0].title == "Léa")
        #expect(menu.items[0].subtitle == "12,400 words written")
    }

    @Test func feedbackAndUpdatesAppearOnlyWhenConfigured() {
        var actions = SineaMenu.Actions()
        actions.sendFeedback = {}
        actions.checkForUpdates = {}
        let menu = SineaMenu(state: SineaMenu.State(isPaused: true, canCheckForUpdates: false), actions: actions)
        #expect(menu.items.map(\.id).prefix(5) == ["header", "header-divider", "whats-new", "feedback", "updates"])
        #expect(menu.items.first { $0.id == "updates" }?.isEnabled == false)
        #expect(menu.items.first { $0.id == "pause" }?.title == "Resume Sinea")
        #expect(menu.items[0].title == "Sinea")
        #expect(menu.items[0].subtitle == "No words written yet")
    }

    @Test func theMenuBarOffersUpdatesOnlyWhenConfigured() {
        #expect(!AppMenu(state: AppMenu.State(), actions: AppMenu.Actions()).items.contains { $0.id == "updates" })
        var actions = AppMenu.Actions()
        actions.checkForUpdates = {}
        #expect(AppMenu(state: AppMenu.State(), actions: actions).items.map(\.id).suffix(3) == ["updates", "quit-divider", "quit"])
        #expect(!AppMenu(state: AppMenu.State(), actions: actions, surface: .pill).items.contains { $0.id == "updates" })
    }

    @Test func privacyCopySaysExactlyWhatConnects() {
        #expect(PrivacySettings.connectionNote(updates: false, license: false).detail.hasPrefix("Sinea never connects to the internet."))
        let updates = PrivacySettings.connectionNote(updates: true, license: false)
        #expect(updates.detail.hasPrefix("Sinea goes online only to check for updates."))
        let both = PrivacySettings.connectionNote(updates: true, license: true)
        #expect(both.detail.contains("updates and to verify your license with Polar"))
        #expect(both.title == "What you write never leaves this Mac")
    }
}
