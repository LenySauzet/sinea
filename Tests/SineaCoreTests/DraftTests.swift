import Testing

@testable import SineaCore

struct DraftTests {
    @Test func appliesEditsAtTheEnd() {
        var draft = Draft()
        draft.apply(TextEdit(inserting: "Bonjour"))
        draft.apply(TextEdit(inserting: " toi"))
        draft.apply(TextEdit(deleting: 3, inserting: "vous"))
        #expect(draft.text == "Bonjour vous")
    }

    @Test func undoesAndRedoes() {
        var draft = Draft()
        draft.apply(TextEdit(inserting: "Salut"))
        draft.apply(TextEdit(inserting: " Léa"))
        let undid = draft.undo()
        #expect(undid)
        #expect(draft.text == "Salut")
        let redid = draft.redo()
        #expect(redid)
        #expect(draft.text == "Salut Léa")
    }

    @Test func aNewEditClearsTheRedoHistory() {
        var draft = Draft()
        draft.apply(TextEdit(inserting: "a"))
        draft.undo()
        draft.apply(TextEdit(inserting: "b"))
        let redid = draft.redo()
        #expect(!redid)
        #expect(draft.text == "b")
    }

    @Test func countsRevisions() {
        var draft = Draft()
        let start = draft.revision
        draft.apply(TextEdit(inserting: "x"))
        draft.apply(TextEdit(inserting: ""))
        #expect(draft.revision == start + 1)
    }

    @Test func deletesNoMoreThanItHas() {
        var draft = Draft(text: "ok")
        draft.deleteBackward(5)
        #expect(draft.text.isEmpty)
    }
}
