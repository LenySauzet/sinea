import Testing

@testable import SineaCore

struct TextShortcutsTests {
    private let shortcuts = TextShortcuts([
        TextShortcut(trigger: "@@", expansion: "lea@example.com"), TextShortcut(trigger: "adr", expansion: "12 rue des Lilas"),
    ])

    @Test func expandsTriggersCaseInsensitively() {
        #expect(shortcuts.expansion(for: "ADR") == "12 rue des Lilas")
        #expect(shortcuts.expansion(for: "adresse") == nil)
    }

    @Test func expandsTheTokenBeforeTheCaret() {
        #expect(shortcuts.expansionEdit(endingAt: "Écris à @@") == TextEdit(deleting: 2, inserting: "lea@example.com"))
        #expect(shortcuts.expansionEdit(endingAt: "Écris à ") == nil)
    }
}
