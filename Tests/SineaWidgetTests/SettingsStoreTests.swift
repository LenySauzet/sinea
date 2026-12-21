import Foundation
import SineaCore
import Testing

@testable import Sinea

struct SettingsStoreTests {
    let defaults = MemoryDefaults()

    @Test func customWordsAreTrimmedUniqueAndSorted() {
        let settings = SettingsStore(defaults: defaults)
        settings.addCustomWord("  zorglub ")
        settings.addCustomWord("Anthropic")
        settings.addCustomWord("zorglub")
        settings.addCustomWord("   ")
        #expect(settings.customWords == ["Anthropic", "zorglub"])
        settings.removeCustomWord("zorglub")
        #expect(settings.customWords == ["Anthropic"])
    }

    @Test func customWordsRememberWhenTheyWereAdded() {
        let added = Date(timeIntervalSince1970: 1_800_000_000)
        let settings = SettingsStore(defaults: defaults)
        settings.addCustomWord("Figma", at: added)
        #expect(SettingsStore(defaults: defaults).customWordDates == ["Figma": added])
        settings.removeCustomWord("Figma")
        #expect(SettingsStore(defaults: defaults).customWordDates.isEmpty)
    }

    @Test func textShortcutReplacesTheSameTriggerWhateverItsCase() {
        let settings = SettingsStore(defaults: defaults)
        settings.addTextShortcut(trigger: "brb", expansion: "be right back")
        settings.addTextShortcut(trigger: " BRB ", expansion: "back soon")
        settings.addTextShortcut(trigger: "two words", expansion: "ignored")
        settings.addTextShortcut(trigger: "empty", expansion: "")
        #expect(settings.textShortcuts == [TextShortcut(trigger: "BRB", expansion: "back soon")])
    }

    @Test func vocabularyAddsOnlyAlphabeticTriggers() {
        let settings = SettingsStore(defaults: defaults)
        settings.addCustomWord("Sinea")
        settings.addTextShortcut(trigger: "asap", expansion: "as soon as possible")
        settings.addTextShortcut(trigger: "@me", expansion: "me@example.com")
        #expect(settings.vocabulary == ["Sinea", "asap"])
    }

    @Test func changingLanguageSelectsItsDefaultLayout() {
        let settings = SettingsStore(defaults: defaults)
        settings.language = .english
        #expect(settings.layout == .qwerty)
    }

    @Test func choicesSurviveARelaunch() {
        let settings = SettingsStore(defaults: defaults)
        settings.language = .english
        settings.shortcut = .shiftCommandSpace
        settings.playsHaptics = false
        settings.addTextShortcut(trigger: "ty", expansion: "thank you")
        let relaunched = SettingsStore(defaults: defaults)
        #expect(relaunched.language == .english)
        #expect(relaunched.layout == .qwerty)
        #expect(relaunched.shortcut == .shiftCommandSpace)
        #expect(!relaunched.playsHaptics)
        #expect(relaunched.textShortcuts == settings.textShortcuts)
    }
}
