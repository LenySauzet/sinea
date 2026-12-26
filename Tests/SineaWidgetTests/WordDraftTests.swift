import Foundation
import Testing

@testable import Sinea

struct WordDraftTests {
    @Test func refusesADuplicateWhateverTheCaseAndABlankWord() {
        var draft = WordDraft()
        #expect(draft.isBlank && !draft.canSave(among: ["Figma"]))
        draft.word = " figma "
        #expect(draft.problem(among: ["Figma"]) == "Already in your dictionary")
        #expect(!draft.canSave(among: ["Figma"]))
        draft.word = " Notion "
        #expect(draft.problem(among: ["Figma"]) == nil)
        #expect(draft.canSave(among: ["Figma"]))
    }

    @Test func addsTheTrimmedWord() {
        let settings = SettingsStore(defaults: MemoryDefaults())
        var draft = WordDraft()
        draft.word = "  Wispr "
        #expect(draft.save(into: settings) == "Wispr")
        #expect(settings.customWords == ["Wispr"])
        draft.word = "wispr"
        #expect(draft.save(into: settings) == nil)
        #expect(settings.customWords == ["Wispr"])
    }

    @Test func editingRenamesInPlaceAndKeepsTheDate() {
        let settings = SettingsStore(defaults: MemoryDefaults())
        let added = Date(timeIntervalSince1970: 1_800_000_000)
        settings.addCustomWord("Figma", at: added)
        settings.addCustomWord("Notion")
        var draft = WordDraft(editing: "Figma")
        #expect(draft.word == "Figma" && draft.canSave(among: settings.customWords))
        draft.word = "notion"
        #expect(!draft.canSave(among: settings.customWords))
        draft.word = "FigJam"
        #expect(draft.save(into: settings) == "FigJam")
        #expect(settings.customWords == ["FigJam", "Notion"])
        #expect(settings.customWordDates["FigJam"] == added)
    }

    @Test func savingAnUntouchedEditChangesNothing() {
        let settings = SettingsStore(defaults: MemoryDefaults())
        let added = Date(timeIntervalSince1970: 1_800_000_000)
        settings.addCustomWord("Figma", at: added)
        #expect(WordDraft(editing: "Figma").save(into: settings) == "Figma")
        #expect(settings.customWords == ["Figma"] && settings.customWordDates["Figma"] == added)
    }
}
