import Foundation
import SineaAssist
import SineaCore
import SineaFlow

enum FlowRevision {
    private static let alternativeReadings = 3

    @MainActor
    static func run(model: String, showsFailures: Bool) async throws {
        guard Reviser.isAvailable else { return print("Apple Intelligence indisponible") }
        let recognizer = FlowRecognizer(
            network: try await FlowSetup.network(named: model), languageModel: try FlowSetup.languageModel(),
            weights: FlowSetup.shippedWeights)
        let records = try FlowSetup.recordedPhrases(in: FlowSetup.requestedSplit ?? .test)
        let usesReadings = !Environment.isSet("NOREADINGS")
        let reviser = Reviser()
        var before = Tally()
        var after = Tally()
        var waited = Duration.zero
        for record in records {
            let expected = LanguageModel.tokens(in: record.sentence)
            let reading = try recognizer.read(record.strokes.map(\.points), before: [], finishing: true)
            let readings =
                usesReadings
                ? SwipedWord.flowed(reading.best, alternatives: reading.candidates.dropFirst().prefix(alternativeReadings).map(\.words))
                    .filter { !$0.readings.isEmpty } : []
            let text = reading.best.joined(separator: " ")
            reviser.prepare(vocabulary: [])
            var revised: String?
            waited += await ContinuousClock().measure { revised = await reviser.revise(text, readings: readings) }
            let final = LanguageModel.tokens(in: revised ?? text)
            before.record(expected: expected, decoded: reading.best)
            after.record(expected: expected, decoded: final)
            if showsFailures, final != reading.best || final != expected {
                print(
                    "      « \(expected.joined(separator: " ")) »\n        Flow     : \(text)\n        relu     : \(revised ?? "(inchangé)")"
                )
            }
        }
        print(
            String(
                format: "%d phrases : Flow %.1f %% mots, %.1f %% phrases → après relecture %.1f %% mots, %.1f %% phrases", records.count,
                100 * before.wordAccuracy, 100 * before.phraseAccuracy, 100 * after.wordAccuracy, 100 * after.phraseAccuracy))
        print("  relecture : \(waited / max(records.count, 1)) par phrase")
    }
}
