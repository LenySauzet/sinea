import Foundation
import SineaCore
import SineaFlow

extension TypingSession {
    private static let wordBeat: Duration = .milliseconds(90)
    private static let flowContextLength = 3

    var flowContext: [String] {
        let sentence = before.split(omittingEmptySubsequences: false) { ".?!\n".contains($0) }.last ?? ""
        return Array(LanguageModel.tokens(in: String(sentence)).suffix(Self.flowContextLength))
    }

    func prepareFlowReader() -> Bool {
        guard settings.tracesPhrases, recording == nil,
            let recognizer = decoders.flowRecognizer(for: state.language, layout: state.layout.id)
        else { return false }
        if flowReader?.source !== recognizer {
            let reader = FlowReader(source: recognizer)
            reader.onReading = { [weak self] reading in self?.showFlow(reading) }
            flowReader = reader
        }
        return true
    }

    func finishFlow(_ finished: Ink) {
        guard let flowReader else { return }
        endTrail(accepted: true)
        let context = flowContext
        let previous = landingFlow
        landingFlowCount += 1
        landingFlow = Task {
            let reading = await flowReader.finish([finished.points], after: context)
            await previous?.value
            land(reading, of: finished)
            landingFlowCount -= 1
            if landingFlowCount == 0 { landingFlow = nil }
        }
    }

    func confirmFlows(in sentText: String) {
        defer { pendingFlows = [] }
        let confirmed = FlowConfirmation.confirmed(pendingFlows.map(\.words), in: sentText)
        for (flow, words) in zip(pendingFlows, confirmed) {
            guard let words else { continue }
            flows.write(
                PhraseRecord(
                    language: state.language, layout: state.layout.id, sentence: words.joined(separator: " "), strokes: [flow.stroke]))
        }
    }

    func takeTracedPhrase() -> Bool {
        defer { tracedPhraseSinceSend = false }
        return tracedPhraseSinceSend
    }

    private func land(_ reading: FlowReading, of finished: Ink) {
        guard !reading.mayBeOneWord else {
            if ink == nil { clearComposing() }
            return insertWord(from: decode(finished.points, after: before), trace: finished.stroke)
        }
        insertFlow(reading)
        if settings.recordsTraces, !reading.best.isEmpty {
            pendingFlows.append((reading.best, finished.stroke))
        }
    }

    private func showFlow(_ reading: FlowReading) {
        guard let current = ink, current.flows else { return }
        transcript.update(with: reading)
        if reading.mayBeOneWord {
            state.composingSettled = 0
            state.composingSteady = 0
            return preview(current.points)
        }
        playWordBeats(reaching: transcript.words.count)
        previewedWord = nil
        var context = before
        let settled = composed(transcript.settled, after: &context)
        let live = transcript.pending.isEmpty ? transcript.tentative.suffix(1) : []
        let steady = settled + composed(Array(transcript.tentative.dropLast(live.count)), after: &context)
        var phrase = steady + composed(Array(live), after: &context)
        if !transcript.pending.isEmpty { phrase += composer.separator(after: context) + transcript.pending }
        state.composing = phrase.isEmpty ? nil : phrase
        state.composingSettled = settled.count
        state.composingSteady = steady.count
        state.emphasizedLetters = Set(transcript.pending)
    }

    private func playWordBeats(reaching wordCount: Int) {
        let gained = wordCount - max(wordsHeard, 1)
        wordsHeard = max(wordsHeard, wordCount)
        for beat in 0..<max(gained, 0) {
            Task { [haptics] in
                try? await Task.sleep(for: Self.wordBeat * beat)
                haptics.play(.step)
            }
        }
    }

    private func composed(_ words: [String], after context: inout String) -> String {
        var text = ""
        for word in words {
            let inserting = composer.wordEdit(for: word, after: context, shift: state.shift).edit.inserting
            text += inserting
            context += inserting
        }
        return text
    }

    private func insertFlow(_ reading: FlowReading) {
        if ink == nil { clearComposing() }
        guard let best = reading.candidates.first, !best.words.isEmpty else { return refresh() }
        let doubt = reading.mostUncertainChoice.flatMap { $0.margin < Self.confidentScoreGap ? $0 : nil }
        var inserted: [CorrectableWord] = []
        for choice in reading.choices {
            insert(
                best.words[choice.index], alternatives: Array(choice.alternatives.prefix(Self.maximumAlternatives)),
                isConfident: choice.index != doubt?.index, flowed: true)
            if let word = correctable { inserted.append(word) }
        }
        if let doubt, doubt.index < best.words.count - 1, inserted.indices.contains(doubt.index) {
            let word = inserted[doubt.index]
            correctable = CorrectableWord(
                range: word.range, revision: state.draft.revision, leadingLength: 0, isFresh: false, isConfident: false,
                casing: word.casing, alternatives: word.alternatives)
        }
        tracedPhraseSinceSend = true
        let others = doubt == nil ? [] : reading.candidates.dropFirst().prefix(Self.maximumReadings).map(\.words)
        swiped.append(contentsOf: SwipedWord.flowed(best.words, alternatives: others))
        haptics.play(.word)
        refresh()
    }
}
