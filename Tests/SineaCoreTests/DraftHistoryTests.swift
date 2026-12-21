import Testing

@testable import SineaCore

struct DraftHistoryTests {
    @Test func undoRestoresAReplacedSelectionAndRedoRestoresTheCaret() {
        var draft = Draft(text: "Je suis contant")
        draft.select(8..<15)
        draft.apply(TextEdit(inserting: "content"))
        draft.undo()
        #expect(draft.text == "Je suis contant")
        #expect(draft.selection == 8..<15)
        draft.redo()
        #expect(draft.text == "Je suis content")
        #expect(draft.selection == 15..<15)
    }

    @Test func reportsAnEmptyHistory() {
        var draft = Draft(text: "abc")
        let undid = draft.undo()
        let redid = draft.redo()
        #expect(!undid && !redid)
    }

    @Test func movingTheCaretIsNotAnUndoStep() {
        var draft = Draft(text: "abc")
        let revision = draft.revision
        draft.moveCaret(to: 1)
        #expect(draft.revision == revision + 1)
        let undid = draft.undo()
        #expect(!undid)
        #expect(draft.caret == 1)
    }

    @Test func ignoresEditsThatChangeNothing() {
        var draft = Draft(text: "abc")
        draft.moveCaret(to: 0)
        let revision = draft.revision
        draft.deleteBackward()
        draft.replaceAll(with: "abc")
        draft.select(0..<0)
        #expect(draft.revision == revision)
        let undid = draft.undo()
        #expect(!undid)
    }

    @Test func deletesARangeAndRestoresItOnUndo() {
        var draft = Draft(text: "un deux trois")
        draft.delete(2..<7)
        #expect(draft.text == "un trois")
        #expect(draft.caret == 2)
        draft.undo()
        #expect(draft.text == "un deux trois")
        #expect(draft.selectedText == " deux")
    }

    @Test func replacesEverythingAsOneUndoableStep() {
        var draft = Draft(text: "brouillon")
        draft.moveCaret(to: 3)
        draft.replaceAll(with: "Texte final")
        #expect(draft.isCaretAtEnd)
        draft.clear()
        #expect(draft.isEmpty)
        draft.undo()
        #expect(draft.text == "Texte final")
        draft.undo()
        #expect(draft.text == "brouillon")
        #expect(draft.caret == 3)
    }

    @Test func forgetsTheOldestStepsBeyondTheHistoryLimit() {
        var draft = Draft()
        for _ in 0..<250 {
            draft.apply(TextEdit(inserting: "x"))
        }
        var undone = 0
        while draft.undo() { undone += 1 }
        #expect(undone == 200)
        #expect(draft.text == String(repeating: "x", count: 50))
    }
}
