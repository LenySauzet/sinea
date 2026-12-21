import Testing

@testable import SineaCore

struct DraftSelectionTests {
    @Test func clampsSelectionsToTheText() {
        var draft = Draft(text: "abc")
        draft.select(-4..<2)
        #expect(draft.selection == 0..<2)
        draft.select(2..<10)
        #expect(draft.selection == 2..<3)
        draft.select(7..<9)
        #expect(draft.selection == 3..<3)
    }

    @Test func splitsTheTextAroundTheSelection() {
        var draft = Draft(text: "Bonjour le monde")
        draft.select(8..<10)
        #expect(draft.textBeforeSelection == "Bonjour ")
        #expect(draft.selectedText == "le")
        #expect(draft.textAfterSelection == " monde")
        #expect(!draft.isCaretAtEnd)
    }

    @Test func deletesSeveralCharactersBeforeTheCaret() {
        var draft = Draft(text: "Bonjour")
        draft.moveCaret(to: 3)
        draft.deleteBackward(2)
        #expect(draft.text == "Bjour")
        #expect(draft.caret == 1)
    }

    @Test func treatsWhitespaceAsBlank() {
        #expect(Draft(text: " \n ").isBlank)
        #expect(!Draft(text: " a ").isBlank)
        #expect(Draft().isEmpty)
    }
}
