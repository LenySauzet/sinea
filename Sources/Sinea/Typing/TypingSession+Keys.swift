import Foundation
import SineaCore

extension TypingSession {
    private static let keyFlashDuration: Duration = .milliseconds(140)

    func press(_ key: Key) {
        flash(key)
        if recording != nil {
            if case .backspace = key.role { discardRecordedStrokes() }
            return
        }
        switch key.role {
        case .letter(let character), .symbol(let character):
            type(character, shift: state.shift)
        case .space:
            insertSpace()
        case .backspace:
            if currentCorrectable?.isFresh == true { deleteBackward() } else { deleteWordBackward() }
        case .shift:
            toggleShift()
        case .newline:
            insertNewline()
        }
    }

    func type(_ character: Character, shift: ShiftState) {
        state.animatesEdits = false
        let fresh = currentCorrectable.flatMap { $0.isFresh ? $0 : nil }
        let predecessor: Predecessor =
            switch fresh.map({ state.draft.caret - $0.range.upperBound }) {
            case .none: .text
            case 0: .insertedWord
            default: .insertedWordAndSpace
            }
        if fresh == nil, !character.isLetter, !character.isNumber { completeWord() }
        state.draft.apply(composer.characterEdit(character, after: before, shift: shift, predecessor: predecessor))
        correctable = nil
        if state.shift == .once, character.isLetter { state.shift = .off }
        refresh()
    }

    func insertSpace() {
        state.animatesEdits = false
        guard recording == nil else { return }
        let now = ContinuousClock.now
        let isSecondTap = lastSpaceTap.map { now - $0 < Self.doubleTapInterval } ?? false
        if !isSecondTap, acceptCompletion() {
            lastSpaceTap = now
            return
        }
        completeWord()
        state.draft.apply(composer.spaceEdit(after: before, isSecondTap: isSecondTap))
        lastSpaceTap = isSecondTap ? nil : now
        correctable = nil
        refresh()
    }

    private func flash(_ key: Key) {
        state.flashedKeyID = key.id
        Task { [weak self] in
            try? await Task.sleep(for: Self.keyFlashDuration)
            guard let self, self.state.flashedKeyID == key.id else { return }
            self.state.flashedKeyID = nil
        }
    }

    private func toggleShift() {
        let now = ContinuousClock.now
        let isDoubleTap = lastShiftTap.map { now - $0 < Self.doubleTapInterval } ?? false
        lastShiftTap = now
        state.shift =
            switch state.shift {
            case .off: .once
            case .once: isDoubleTap ? .locked : .off
            case .locked: .off
            }
    }
}
