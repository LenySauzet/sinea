import SineaCore
import Testing

@testable import Sinea

struct TextShortcutDraftTests {
    let existing = [TextShortcut(trigger: "addr", expansion: "12 rue des Lilas"), TextShortcut(trigger: "sig", expansion: "Léa")]

    @Test func explainsWhyAShortcutCantBeSaved() {
        var draft = TextShortcutDraft()
        #expect(!draft.canSave(among: existing))
        draft.trigger = "my addr"
        draft.expansion = "Home"
        #expect(draft.problem(among: existing) == "Shortcuts can’t contain spaces.")
        draft.trigger = "ADDR"
        #expect(draft.problem(among: existing) == "“ADDR” is already a shortcut.")
        draft.trigger = "home"
        #expect(draft.problem(among: existing) == nil)
        #expect(draft.canSave(among: existing))
        draft.expansion = "  "
        #expect(!draft.canSave(among: existing))
    }

    @Test func editingKeepsItsOwnTriggerAndCanRenameIt() {
        let settings = SettingsStore(defaults: MemoryDefaults())
        for shortcut in existing { settings.addTextShortcut(trigger: shortcut.trigger, expansion: shortcut.expansion) }
        var draft = TextShortcutDraft(editing: settings.textShortcuts[0])
        #expect(draft.problem(among: settings.textShortcuts) == nil)
        draft.trigger = "home"
        draft.save(into: settings)
        #expect(settings.textShortcuts.map(\.trigger) == ["home", "sig"])
        #expect(settings.textShortcuts[0].expansion == "12 rue des Lilas")
    }
}
