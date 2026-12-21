import Foundation
import SineaCore
import SineaFlow

enum FlowTuning {
    private static let languageWeights: [Float] = [0.8, 1.1, 1.4, 1.8, 2.2, 2.7]
    private static let wordBonuses: [Float] = [0, 1, 2, 3, 4]

    private struct Sample {
        let expected: [String]
        let frames: [[Float]]
    }

    static func run(model: String) async throws {
        let network = try await FlowSetup.network(named: model)
        let languageModel = try FlowSetup.languageModel()
        let trie = GestureTrie(languageModel: languageModel)

        func samples(in split: FlowSetup.Split) throws -> [Sample] {
            try FlowSetup.recordedPhrases(in: split).map { record in
                Sample(
                    expected: LanguageModel.tokens(in: record.sentence),
                    frames: try network.logProbabilities(for: record.strokes.map(\.points)))
            }
        }

        func tally(_ samples: [Sample], _ weights: PhraseBeamDecoder.Weights) -> Tally {
            let decoder = PhraseBeamDecoder(languageModel: languageModel, trie: trie, weights: weights)
            var tally = Tally()
            for sample in samples {
                tally.record(expected: sample.expected, decoded: decoder.decode(sample.frames, finishing: true).best)
            }
            return tally
        }

        let validation = try samples(in: .validation)
        let test = try samples(in: .test)
        let shipped = FlowSetup.shippedWeights
        let temperatures =
            Environment.value("TEMPERATURES").map { $0.split(separator: ",").compactMap { Float(String($0)) } } ?? [shipped.temperature]
        var best = (weights: shipped, words: -1.0, phrases: -1.0)
        for temperature in temperatures {
            for language in languageWeights {
                for bonus in wordBonuses {
                    var weights = shipped
                    weights.temperature = temperature
                    weights.language = language
                    weights.wordBonus = bonus
                    let result = tally(validation, weights)
                    if (result.wordAccuracy, result.phraseAccuracy) > (best.words, best.phrases) {
                        best = (weights, result.wordAccuracy, result.phraseAccuracy)
                    }
                }
            }
        }
        let tested = tally(test, best.weights)
        print(
            String(
                format:
                    "%@ : température %.1f, poids langue %.1f, bonus %.1f ; validation %.1f %% / %.1f %% ; test %.1f %% mots, %.1f %% phrases",
                model, best.weights.temperature, best.weights.language, best.weights.wordBonus, 100 * best.words, 100 * best.phrases,
                100 * tested.wordAccuracy, 100 * tested.phraseAccuracy))
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(best.weights).write(
            to: BenchPaths.flowWork.appending(path: model).deletingPathExtension().appendingPathExtension("json"))
    }
}
