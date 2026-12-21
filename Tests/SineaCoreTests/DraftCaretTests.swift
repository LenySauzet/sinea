import Testing

@testable import SineaCore

struct DraftCaretTests {
    @Test func insertsAtTheCaret() {
        var draft = Draft(text: "Bonjour monde")
        draft.moveCaret(to: 8)
        draft.apply(TextEdit(inserting: "le "))
        #expect(draft.text == "Bonjour le monde")
        #expect(draft.caret == 11)
        #expect(draft.textBeforeSelection == "Bonjour le ")
    }

    @Test func replacesTheSelection() {
        var draft = Draft(text: "Je suis contant")
        draft.select(8..<15)
        #expect(draft.selectedText == "contant")
        draft.apply(TextEdit(inserting: "content"))
        #expect(draft.text == "Je suis content")
        #expect(draft.isCaretAtEnd)
    }

    @Test func deletesTheSelectionInsteadOfACharacter() {
        var draft = Draft(text: "un deux trois")
        draft.select(3..<8)
        draft.deleteBackward()
        #expect(draft.text == "un trois")
    }

    @Test func restoresTheSelectionOnUndo() {
        var draft = Draft(text: "abc")
        draft.moveCaret(to: 1)
        draft.apply(TextEdit(inserting: "x"))
        draft.undo()
        #expect(draft.text == "abc")
        #expect(draft.caret == 1)
    }

    @Test func clampsTheCaret() {
        var draft = Draft(text: "abc")
        draft.moveCaret(to: 10)
        #expect(draft.caret == 3)
    }
}
