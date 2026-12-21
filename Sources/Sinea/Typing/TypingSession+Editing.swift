import Foundation
import SineaCore

extension TypingSession {
    func perform(_ action: TextAction) {
        if recording != nil {
            if action == .delete(.character, forward: false) { discardRecordedStrokes() }
            return
        }
        if ink != nil { cancelInk() }
        switch action {
        case .selectAll:
            state.animatesEdits = false
            state.draft.select(0..<state.draft.text.count)
            state.selectionFocus = state.draft.text.count
            haptics.play(.step)
            edited()
        case .move(let motion, let forward, let extending):
            move(by: motion, forward: forward, extending: extending)
        case .delete(.character, forward: false):
            deleteBackward()
        case .delete(.word, forward: false):
            deleteWordBackward()
        case .delete(let motion, let forward):
            deleteSpan(by: motion, forward: forward)
        }
    }

    func select(_ range: Range<Int>) {
        guard ink == nil, recording == nil else { return }
        let bounded = min(max(range.lowerBound, 0), state.draft.text.count)..<min(max(range.upperBound, 0), state.draft.text.count)
        guard bounded != state.draft.selection else { return }
        state.animatesEdits = false
        state.draft.select(bounded)
        haptics.play(.step)
        edited()
    }

    func deleteLetterBackward() {
        if recording != nil { return discardRecordedStrokes() }
        if ink != nil { return cancelInk() }
        guard !state.draft.isEmpty else { return }
        state.animatesEdits = false
        stats.noteCorrection()
        state.draft.deleteBackward()
        haptics.play(.removal)
        edited()
    }

    func deleteBackward() {
        state.animatesEdits = false
        stats.noteCorrection()
        if state.draft.selection.isEmpty, let word = currentCorrectable, word.isFresh {
            let start = word.range.lowerBound - word.leadingLength
            if let record = word.record {
                rejectedTrace = RejectedTrace(record: record, start: start)
                settle(record, as: nil)
                if word.selection == 0 { stats.noteCorrectedWord() }
            }
            state.draft.deleteBackward(state.draft.caret - start)
            haptics.play(.removal)
        } else {
            state.draft.deleteBackward()
        }
        edited()
    }

    func deleteWordBackward() {
        state.animatesEdits = false
        stats.noteCorrection()
        if state.draft.selection.isEmpty {
            let trailingSpaces = before.reversed().prefix { $0 == " " }.count
            let word = before.dropLast(trailingSpaces).reversed().prefix { !$0.isWhitespace }.count
            state.draft.deleteBackward(max(trailingSpaces + word, 1))
        } else {
            state.draft.deleteBackward()
        }
        haptics.play(.removal)
        edited()
    }

    func cutSelection() -> String? {
        guard recording == nil else { return nil }
        let selection = state.draft.selection
        guard !selection.isEmpty else { return nil }
        let text = state.draft.selectedText
        state.animatesEdits = false
        state.draft.delete(selection)
        state.selectionFocus = nil
        haptics.play(.removal)
        edited()
        return text
    }

    func undo() {
        if recording != nil { return discardRecordedStrokes() }
        guard state.draft.undo() else { return }
        stats.noteCorrection()
        haptics.play(.structure)
        edited()
    }

    func redo() {
        guard recording == nil, state.draft.redo() else { return }
        haptics.play(.structure)
        edited()
    }

    func insertNewline() {
        state.animatesEdits = false
        guard recording == nil else { return }
        completeWord()
        state.draft.apply(TextEdit(inserting: "\n"))
        haptics.play(.structure)
        edited()
    }

    func insertTyped(_ typed: String) {
        guard recording == nil else { return }
        state.animatesEdits = false
        state.composing = nil
        for character in typed {
            if character.isWhitespace {
                completeWord()
                state.draft.apply(TextEdit(inserting: String(character)))
                correctable = nil
            } else if character.isLetter || character.isPunctuation, currentCorrectable?.isFresh == true {
                type(character, shift: .off)
            } else {
                state.draft.apply(TextEdit(inserting: String(character)))
                correctable = nil
            }
        }
        refresh()
    }

    func setComposing(_ composing: String?) {
        guard ink == nil, recording == nil else { return }
        state.composing = composing
    }

    private func move(by motion: TextMotion, forward: Bool, extending: Bool) {
        let selection = state.draft.selection
        let focus =
            state.selectionFocus.flatMap { $0 == selection.lowerBound || $0 == selection.upperBound ? $0 : nil } ?? selection.upperBound
        let anchor = selection.isEmpty ? focus : focus == selection.lowerBound ? selection.upperBound : selection.lowerBound
        if !extending, !selection.isEmpty, motion == .character {
            state.selectionFocus = nil
            return moveCaret(to: forward ? selection.upperBound : selection.lowerBound)
        }
        let origin = extending ? focus : forward ? selection.upperBound : selection.lowerBound
        let target = target(from: origin, by: motion, forward: forward)
        guard extending else {
            state.selectionFocus = nil
            return moveCaret(to: target)
        }
        state.animatesEdits = false
        state.draft.select(min(anchor, target)..<max(anchor, target))
        state.selectionFocus = target
        haptics.play(.step)
        edited()
    }

    private func moveCaret(to offset: Int) {
        state.animatesEdits = false
        let previous = state.draft.selection
        state.draft.moveCaret(to: offset)
        if state.draft.selection != previous { haptics.play(.step) }
        edited()
    }

    private func deleteSpan(by motion: TextMotion, forward: Bool) {
        let selection = state.draft.selection
        let span =
            selection.isEmpty
            ? {
                let target = target(from: selection.lowerBound, by: motion, forward: forward)
                return min(target, selection.lowerBound)..<max(target, selection.lowerBound)
            }() : selection
        guard !span.isEmpty else { return }
        state.animatesEdits = false
        stats.noteCorrection()
        state.draft.delete(span)
        state.selectionFocus = nil
        haptics.play(.removal)
        edited()
    }

    private func target(from offset: Int, by motion: TextMotion, forward: Bool) -> Int {
        if motion == .line || motion == .verticalLine, let target = state.lineTarget?(offset, motion, forward) { return target }
        return TextNavigation.target(from: offset, by: motion, forward: forward, in: state.draft.text)
    }
}
