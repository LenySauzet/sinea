import Testing

@testable import SineaCore

struct SnippetsTests {
    private let snippets = Snippets([
        Snippet(trigger: "@@", expansion: "lea@example.com"), Snippet(trigger: "adr", expansion: "12 rue des Lilas"),
    ])

    @Test func expandsTriggersCaseInsensitively() {
        #expect(snippets.expansion(for: "ADR") == "12 rue des Lilas")
        #expect(snippets.expansion(for: "adresse") == nil)
    }

    @Test func expandsTheTokenBeforeTheCaret() {
        #expect(snippets.expansionEdit(endingAt: "Écris à @@") == TextEdit(deleting: 2, inserting: "lea@example.com"))
        #expect(snippets.expansionEdit(endingAt: "Écris à ") == nil)
    }
}
