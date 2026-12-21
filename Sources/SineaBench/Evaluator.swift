import SineaCore
import SineaSimulation

struct Evaluator {
    let data: BenchData
    let wordDecoder: GestureDecoder
    let phraseDecoder: PhraseDecoder

    func run(
        _ method: DecodingMethod, style: PhraseStyle, source: BenchData.TraceSource, phrases: [Phrase],
        failures: (Phrase, [String]) -> Void = { _, _ in }
    ) -> Tally {
        var generator = SeededGenerator(seed: 11)
        let recorded = phrases.map { phrase in
            let traces = phrase.words.map { data.trace(for: $0, source: source, using: &generator) }
            return (phrase, PhraseGesture.strokes(for: traces, style: style, using: &generator))
        }
        return run(method, recorded: recorded, failures: failures)
    }

    func run(_ method: DecodingMethod, recorded: [(phrase: Phrase, strokes: [[Point]])], failures: (Phrase, [String]) -> Void = { _, _ in })
        -> Tally
    {
        var tally = Tally()
        for (phrase, strokes) in recorded {
            var decoded: [String] = []
            let elapsed = ContinuousClock().measure { decoded = decode(strokes, with: method) }
            tally.record(expected: phrase.words, decoded: decoded, elapsed: elapsed)
            if decoded != phrase.words { failures(phrase, decoded) }
        }
        return tally
    }

    private func decode(_ strokes: [[Point]], with method: DecodingMethod) -> [String] {
        switch method {
        case .wordByWord:
            var previous: String?
            return strokes.compactMap { stroke in
                let word = wordDecoder.decode(stroke, context: DecodingContext(previousWord: previous), limit: 1).first?.word
                previous = word
                return word
            }
        case .phrase(let segmentation):
            return phraseDecoder.decode(strokes: strokes, segmentation: segmentation, limit: 1).first?.words ?? []
        }
    }
}
