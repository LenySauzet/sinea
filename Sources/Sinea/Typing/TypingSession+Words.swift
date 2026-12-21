import Foundation
import SineaCore

extension TypingSession {
    func insert(_ word: String, alternatives: [String], isConfident: Bool, trace: TimedStroke? = nil, flowed: Bool = false) {
        state.animatesEdits = true
        let record = trace.map {
            TraceRecord(language: state.language, layout: state.layout.id, points: $0.points, times: $0.times, word: word)
        }
        var swipedIndex: Int?
        if let record {
            learnFromRetypedWord()
            if settings.recordsTraces { traces.write(record) }
            let readings = isConfident ? [] : alternatives.filter { $0 != word }.prefix(Self.maximumReadings)
            swiped.append(SwipedWord(word: word, readings: Array(readings)))
            swipedIndex = swiped.count - 1
        }
        if flowed || record != nil { stats.noteTracedWord() }
        let context = before
        let separator = composer.separator(after: context)
        let displayed: String
        let casing: Casing
        if let expansion = shortcuts.expansion(for: word) {
            displayed = expansion
            casing = .lower
        } else {
            let composed = composer.wordEdit(for: word, after: context, shift: state.shift)
            displayed = String(composed.edit.inserting.dropFirst(separator.count))
            casing = composed.casing
        }
        let start = state.draft.selection.lowerBound + separator.count
        state.draft.apply(TextEdit(inserting: separator + displayed + trailingSeparator()))
        correctable = CorrectableWord(
            range: start..<start + displayed.count,
            revision: state.draft.revision,
            leadingLength: separator.count,
            isFresh: true,
            isConfident: isConfident,
            casing: casing,
            alternatives: alternatives,
            record: record,
            swipedIndex: swipedIndex
        )
        rejectedTrace = nil
        if state.shift == .once { state.shift = .off }
        if !flowed { haptics.play(.word) }
        refresh()
    }

    func completeWord() {
        guard state.draft.selection.isEmpty else { return }
        learnFromRetypedWord()
        guard let edit = shortcuts.expansionEdit(endingAt: before) else { return }
        state.draft.apply(edit)
        correctable = nil
    }

    func takeSwipedWords() -> [SwipedWord] {
        defer { swiped = [] }
        return swiped
    }

    func settle(_ record: TraceRecord, as word: String?) {
        if let word { personal.remember(record.points, as: word) }
        guard settings.recordsTraces else { return }
        var settled = record
        settled.word = word
        traces.write(settled)
    }

    func partialWord(in text: String) -> String {
        String(text.reversed().prefix { $0.isLetter || $0 == "'" || $0 == "’" }.reversed())
    }

    private func learnFromRetypedWord() {
        guard let rejected = rejectedTrace, currentCorrectable == nil else { return }
        let word = partialWord(in: before)
        guard !word.isEmpty, rejected.isRetyped(at: before.count - word.count) else { return }
        rejectedTrace = nil
        settle(rejected.record, as: word.lowercased())
    }

    private func trailingSeparator() -> String {
        guard let next = state.draft.textAfterSelection.first else { return " " }
        return next.isLetter || next.isNumber ? " " : ""
    }
}
