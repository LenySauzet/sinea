import Foundation
import SineaCore

extension TypingSession {
    private static let visibleSuggestions = 3
    private static let followerSuggestions = 2
    private static let completionMinimumLength = 3
    private static let completionConfidence: Float = 0.6

    func selectSuggestion(_ index: Int) {
        guard recording == nil, state.suggestions.indices.contains(index) else { return }
        switch state.suggestionKind {
        case .alternatives: selectAlternative(index)
        case .predictions: insertPrediction(state.suggestions[index])
        }
    }

    func cycleAlternatives(backward: Bool) {
        guard recording == nil, let word = currentCorrectable, word.alternatives.count > 1 else { return }
        let count = word.alternatives.count
        selectAlternative((word.selection + (backward ? count - 1 : 1)) % count)
    }

    func wordAtCaret() -> CorrectableWord? {
        let draft = state.draft
        let segment: DraftSegment? =
            if !draft.selection.isEmpty {
                DraftSegment.segments(of: draft.text).first { $0.kind == .word && $0.range == draft.selection }
            } else if !draft.isCaretAtEnd {
                DraftSegment.word(endingAt: draft.caret, in: draft.text)
            } else {
                nil
            }
        guard let segment else { return nil }
        let word = segment.text.lowercased()
        let traced = decode(state.layout.trace(for: word), after: String(draft.text.prefix(segment.range.lowerBound)))
        var alternatives = [word]
        for candidate in traced where !alternatives.contains(candidate.word) {
            alternatives.append(candidate.word)
        }
        return CorrectableWord(
            range: segment.range,
            revision: draft.revision,
            leadingLength: 0,
            isFresh: false,
            isConfident: false,
            casing: Composer.casing(of: segment.text),
            alternatives: Array(alternatives.prefix(Self.maximumAlternatives))
        )
    }

    func showAlternatives(of word: CorrectableWord) {
        predictions?.cancel()
        state.suggestionKind = .alternatives
        state.suggestions = word.alternatives
        state.selectedSuggestion = word.selection
        state.completion = nil
    }

    func requestPredictions() {
        predictions?.cancel()
        let context = before
        let revision = state.draft.revision
        let partial = currentCorrectable == nil ? partialWord(in: context) : ""
        let query = partial.isEmpty && context.last?.isLetter == true ? context + " " : context
        let followers =
            partial.isEmpty ? personal.model.followers(of: composer.previousWord(in: context), limit: Self.followerSuggestions) : []
        let asksQuestion = partial.isEmpty && state.expectsQuestion
        let language = state.language
        let completion = completion(of: partial)
        state.suggestionKind = .predictions
        state.selectedSuggestion = nil
        state.completion = completion
        if let completion { state.suggestions = [completion.word, completion.typed] }
        predictions = Task { [weak self, predictor] in
            let system = await predictor.predictions(after: query, language: language)
            guard let self, !Task.isCancelled, self.ink == nil, self.state.draft.revision == revision else { return }
            var words: [String] = asksQuestion ? ["?"] : []
            if let completion { words = [completion.word, completion.typed] }
            for word in followers + system where !words.contains(where: { $0.caseInsensitiveCompare(word) == .orderedSame }) {
                words.append(word)
            }
            self.state.suggestions = Array(words.prefix(Self.visibleSuggestions))
        }
    }

    func acceptCompletion() -> Bool {
        guard let completion = state.completion, partialWord(in: before) == completion.typed else { return false }
        insertPrediction(completion.word)
        return true
    }

    private func completion(of partial: String) -> Completion? {
        guard partial.count >= Self.completionMinimumLength,
            state.draft.isCaretAtEnd || state.draft.textAfterSelection.first?.isLetter == false,
            let found = decoders.lexicon(for: state.language)?.completion(of: partial), found.share >= Self.completionConfidence
        else { return nil }
        let word = composer.apply(Composer.casing(of: partial), to: found.word)
        guard word.hasPrefix(partial) else { return nil }
        return Completion(typed: partial, word: word)
    }

    private func insertPrediction(_ prediction: String) {
        if prediction.count == 1, let mark = prediction.first, !mark.isLetter {
            return type(mark, shift: .off)
        }
        let partial = currentCorrectable == nil ? partialWord(in: before) : ""
        if !partial.isEmpty { state.draft.deleteBackward(partial.count) }
        if let rejected = rejectedTrace, rejected.isRetyped(at: state.draft.caret) {
            settle(rejected.record, as: prediction.lowercased())
        }
        insert(prediction, alternatives: [prediction], isConfident: true)
    }

    private func selectAlternative(_ index: Int) {
        state.animatesEdits = true
        guard var word = currentCorrectable, word.alternatives.indices.contains(index), index != word.selection else { return }
        let replacement = composer.apply(word.casing, to: word.alternatives[index])
        stats.noteCorrection()
        let wasSelected = state.draft.selection == word.range
        let caretOffset = state.draft.caret - word.range.upperBound
        state.draft.select(word.range)
        state.draft.apply(TextEdit(inserting: replacement))
        let range = word.range.lowerBound..<word.range.lowerBound + replacement.count
        if wasSelected { state.draft.select(range) } else { state.draft.moveCaret(to: range.upperBound + caretOffset) }
        if let swipedIndex = word.swipedIndex, swiped.indices.contains(swipedIndex) {
            swiped[swipedIndex] = SwipedWord(word: word.alternatives[index], readings: [])
        }
        if let record = word.record {
            settle(record, as: word.alternatives[index])
            if word.selection == 0 { stats.noteCorrectedWord() }
        }
        word.range = range
        word.selection = index
        word.revealsAlternatives = true
        word.revision = state.draft.revision
        correctable = word
        haptics.play(.word)
        refresh()
    }
}
