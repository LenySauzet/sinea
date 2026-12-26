import SineaCore
import Testing

@testable import Sinea

struct SnippetDraftTests {
    let existing = [Snippet(trigger: "addr", expansion: "12 rue des Lilas"), Snippet(trigger: "sig", expansion: "Léa")]

    @Test func explainsWhyASnippetCantBeSaved() {
        var draft = SnippetDraft()
        #expect(!draft.hasTrigger && !draft.hasExpansion)
        #expect(!draft.canSave(among: existing))
        draft.trigger = "my addr"
        draft.expansion = "Home"
        #expect(draft.problem(among: existing) == "Triggers can’t contain spaces.")
        draft.trigger = "ADDR"
        #expect(draft.problem(among: existing) == "“ADDR” is already a snippet.")
        draft.trigger = "home"
        #expect(draft.problem(among: existing) == nil)
        #expect(draft.canSave(among: existing))
        draft.expansion = "  "
        #expect(draft.hasTrigger && !draft.hasExpansion)
        #expect(!draft.canSave(among: existing))
    }

    @Test func addsAMultilineSnippetUnderItsTrimmedTrigger() {
        let settings = SettingsStore(defaults: MemoryDefaults())
        var draft = SnippetDraft()
        draft.trigger = " sig "
        draft.expansion = "Léa Martin\nProduct designer"
        #expect(draft.save(into: settings) == Snippet(trigger: "sig", expansion: "Léa Martin\nProduct designer"))
        #expect(settings.snippets.count == 1)
    }

    @Test func refusesToSaveAnInvalidDraft() {
        let settings = SettingsStore(defaults: MemoryDefaults())
        settings.addSnippet(trigger: "addr", expansion: "12 rue des Lilas")
        var draft = SnippetDraft()
        draft.trigger = "addr"
        draft.expansion = "Elsewhere"
        #expect(draft.save(into: settings) == nil)
        #expect(settings.snippets == [Snippet(trigger: "addr", expansion: "12 rue des Lilas")])
    }

    @Test func editingKeepsItsOwnTriggerAndCanRenameIt() {
        let settings = SettingsStore(defaults: MemoryDefaults())
        for snippet in existing { settings.addSnippet(trigger: snippet.trigger, expansion: snippet.expansion) }
        var draft = SnippetDraft(editing: settings.snippets[0])
        #expect(draft.problem(among: settings.snippets) == nil)
        draft.trigger = "home"
        draft.save(into: settings)
        #expect(settings.snippets.map(\.trigger) == ["home", "sig"])
        #expect(settings.snippets[0].expansion == "12 rue des Lilas")
    }
}
