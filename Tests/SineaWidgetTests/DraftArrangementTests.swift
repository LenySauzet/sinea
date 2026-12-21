import SineaCore
import Testing

@testable import Sinea

struct DraftArrangementTests {
    private func typing(_ text: String) -> TypingState {
        let typing = TypingState(layout: .make(.azerty))
        typing.draft = Draft(text: text)
        return typing
    }

    private func carets(in items: [DraftItem]) -> [Int: Bool] {
        Dictionary(
            uniqueKeysWithValues: items.enumerated().compactMap { index, item in
                guard case .caret(let spaced) = item else { return nil }
                return (index, spaced)
            })
    }

    @Test func placesTheCaretAfterTheLastWord() {
        let arrangement = DraftArrangement(typing: typing("Bonjour le"))
        #expect(arrangement.items.count == 3)
        #expect(carets(in: arrangement.items) == [2: false])
    }

    @Test func spacesTheCaretAfterATrailingSpace() {
        let arrangement = DraftArrangement(typing: typing("Bonjour "))
        #expect(carets(in: arrangement.items) == [1: true])
    }

    @Test func doesNotSpaceTheCaretAfterALineBreak() {
        let arrangement = DraftArrangement(typing: typing("a\n "))
        #expect(carets(in: arrangement.items) == [2: false])
    }

    @Test func leavesACaretInsideAWordToTheSegment() {
        let state = typing("Bonjour")
        state.draft.moveCaret(to: 3)
        #expect(carets(in: DraftArrangement(typing: state).items).isEmpty)
    }

    @Test func appendsTheCompletionAfterTheCaret() {
        let state = typing("Je cueille une pomm")
        state.completion = Completion(typed: "pomm", word: "pomme")
        let items = DraftArrangement(typing: state).items
        #expect(items.suffix(2) == [.caret(spaced: false), .completion("e")])
    }

    @Test func splitsTheComposedPhraseIntoWords() {
        let state = typing("Je")
        state.composing = " pense à"
        state.composingSettled = 3
        let items = DraftArrangement(typing: state).items
        #expect(
            items.dropFirst().elementsEqual([
                .composing("pense", index: 0, settled: 2, steady: 0, spaced: true),
                .composing("à", index: 1, settled: -4, steady: -6, spaced: true),
                .caret(spaced: false),
            ]))
    }

    @Test func showsTheSelectionFocusAtTheMovingEnd() {
        let state = typing("Bonjour le monde")
        state.draft.select(0..<7)
        let arrangement = DraftArrangement(typing: state)
        #expect(arrangement.selectionFocus == 7)
        #expect(carets(in: arrangement.items) == [1: false])
    }

    @Test func honoursAFocusHeldAtTheSelectionStart() {
        let state = typing("Bonjour le monde")
        state.draft.select(8..<16)
        state.selectionFocus = 8
        let arrangement = DraftArrangement(typing: state)
        #expect(arrangement.selectionFocus == 8)
        #expect(carets(in: arrangement.items) == [1: true])
    }

    @Test func ignoresAStaleFocus() {
        let state = typing("Bonjour le monde")
        state.draft.select(8..<16)
        state.selectionFocus = 3
        #expect(DraftArrangement(typing: state).selectionFocus == 16)
    }
}
