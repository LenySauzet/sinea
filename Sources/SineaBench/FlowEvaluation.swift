import Foundation
import SineaCore
import SineaFlow

enum FlowEvaluation {
    static func run(model: String, weights: PhraseBeamDecoder.Weights, showsFailures: Bool) async throws {
        let started = ContinuousClock.now
        let recognizer = FlowRecognizer(
            network: try await FlowSetup.network(named: model), languageModel: try FlowSetup.languageModel(), weights: weights)
        print("Mode Flow prêt en \(ContinuousClock.now - started)")
        if Environment.isSet("WORDS") {
            try evaluateWords(with: recognizer, showsFailures: showsFailures)
        } else {
            try evaluatePhrases(with: recognizer, showsFailures: showsFailures)
        }
    }

    private static func evaluatePhrases(with recognizer: FlowRecognizer, showsFailures: Bool) throws {
        let records = try FlowSetup.recordedPhrases(in: FlowSetup.requestedSplit)
        let transcript = LiveTranscript(
            settling: Environment.value("SETTLE") ?? LiveTranscript.settling,
            agreementMargin: Environment.value("AGREE") ?? LiveTranscript.agreementMargin,
            confirmations: Environment.value("CONFIRM") ?? LiveTranscript.confirmations
        )
        var tally = Tally()
        var live = LiveTally()
        var inReach = 0
        var lone = 0
        var oneTap = 0
        for record in records {
            let expected = LanguageModel.tokens(in: record.sentence)
            let strokes = record.strokes.map(\.points)
            var reading = FlowReading.empty
            let elapsed = try ContinuousClock().measure { reading = try recognizer.read(strokes, before: [], finishing: true) }
            try live.replay(
                strokes.flatMap(\.self), expected: expected, final: reading, with: recognizer, transcript: transcript,
                showsFailures: showsFailures)
            let decoded = reading.best
            tally.record(expected: expected, decoded: decoded, elapsed: elapsed)
            inReach += reading.candidates.contains { $0.words == expected } ? 1 : 0
            lone += reading.mayBeOneWord ? 1 : 0
            oneTap += isOneTapAway(reading, from: expected) ? 1 : 0
            if showsFailures, decoded != expected {
                print("      « \(expected.joined(separator: " ")) » → « \(decoded.joined(separator: " ")) »")
            }
        }
        let count = Double(max(records.count, 1))
        print(
            String(
                format: "Flow sur %d phrases réelles : mots justes %.1f %%, phrases justes %.1f %%", records.count,
                100 * tally.wordAccuracy, 100 * tally.phraseAccuracy))
        print(
            String(
                format:
                    "  phrase juste parmi les lectures proposées : %.1f %%, une lecture en un mot : %.1f %%, juste en un toucher au plus : %.1f %%",
                100 * Double(inReach) / count, 100 * Double(lone) / count, 100 * Double(oneTap) / count))
        print(
            "  lecture finale \(tally.elapsed / max(records.count, 1)) par phrase, lecture en direct \(live.time / max(live.updates, 1)) par mise à jour"
        )
        live.report(words: tally.words)
    }

    private static func isOneTapAway(_ reading: FlowReading, from expected: [String]) -> Bool {
        let decoded = reading.best
        if decoded == expected { return true }
        guard let doubt = reading.mostUncertainChoice, decoded.count == expected.count else { return false }
        return doubt.alternatives.contains { alternative in
            var fixed = decoded
            fixed[doubt.index] = alternative
            return fixed == expected
        }
    }

    private static func evaluateWords(with recognizer: FlowRecognizer, showsFailures: Bool) throws {
        let journal = (try? String(contentsOf: BenchPaths.wordJournal, encoding: .utf8)) ?? ""
        let records = TraceRecord.latest(in: journal).filter { $0.layout == .azerty && $0.word?.isEmpty == false }
        var first = 0
        var reached = 0
        var split = 0
        var single = 0
        for record in records {
            let expected = LanguageModel.tokens(in: record.word ?? "")
            let reading = try recognizer.read([record.points], before: [], finishing: true)
            first += reading.best == expected ? 1 : 0
            reached += reading.candidates.contains { $0.words == expected } ? 1 : 0
            split += reading.best.count > expected.count ? 1 : 0
            single += reading.mayBeOneWord ? 1 : 0
            if showsFailures, reading.best != expected {
                print("      \(expected.joined(separator: " ")) → \(reading.best.joined(separator: " "))")
            }
        }
        let count = Double(max(records.count, 1))
        print(
            String(
                format:
                    "Flow sur %d mots tracés seuls : premier choix %.1f %%, parmi les lectures proposées %.1f %%, coupés en plusieurs mots %.1f %%, une lecture en un mot parmi elles : %.1f %%",
                records.count, 100 * Double(first) / count, 100 * Double(reached) / count, 100 * Double(split) / count,
                100 * Double(single) / count))
    }
}
