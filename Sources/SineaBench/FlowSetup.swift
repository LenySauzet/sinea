import CoreML
import Foundation
import SineaCore
import SineaFlow

enum FlowSetup {
    enum Split: String {
        case test
        case validation
        case train

        private static let cycle: [Split] = [.test, .validation, .train, .train, .train]

        init(promptIndex: Int?) {
            self = promptIndex.map { Self.cycle[$0 % Self.cycle.count] } ?? .train
        }
    }

    static var shippedWeights: PhraseBeamDecoder.Weights {
        let url = BenchPaths.shippedFlow.appending(path: "weights.json")
        return (try? JSONDecoder().decode(PhraseBeamDecoder.Weights.self, from: Data(contentsOf: url))) ?? .init()
    }

    static func network(named model: String) async throws -> FlowNetwork {
        try FlowNetwork(contentsOf: try await MLModel.compileModel(at: BenchPaths.flowWork.appending(path: model)))
    }

    static func languageModel() throws -> CompactLanguageModel {
        let url =
            Environment.value("FLOWLM").map { BenchPaths.flowWork.appending(path: $0) }
            ?? BenchPaths.shippedFlow.appending(path: "language-fr.glm")
        return try CompactLanguageModel(contentsOf: url)
    }

    static func recordedPhrases(in split: Split?) throws -> [PhraseRecord] {
        let journal = (try? String(contentsOf: BenchPaths.phraseJournal, encoding: .utf8)) ?? ""
        let repairs =
            (try? JSONDecoder().decode([String: String].self, from: Data(contentsOf: BenchPaths.flowWork.appending(path: "repairs.json"))))
            ?? [:]
        let prompts = try String(contentsOf: BenchPaths.prompts, encoding: .utf8)
            .split(whereSeparator: \.isNewline)
            .enumerated()
            .reduce(into: [String: Int]()) { $0[key(for: String($1.element))] = $1.offset }
        let records = PhraseRecord.all(in: journal)
        let latest = records.reduce(into: [String: UUID]()) { $0[$1.sentence] = $1.id }
        return records.compactMap { record in
            guard latest[record.sentence] == record.id, record.layout == .azerty else { return nil }
            guard split == nil || split == Split(promptIndex: prompts[key(for: record.sentence)]) else { return nil }
            guard let repaired = repairs[record.id.uuidString] else { return record }
            return PhraseRecord(
                id: record.id, language: record.language, layout: record.layout, sentence: repaired, strokes: record.strokes)
        }
    }

    static var requestedSplit: Split? {
        Environment.value("SPLIT").flatMap(Split.init(rawValue:))
    }

    private static func key(for sentence: String) -> String {
        LanguageModel.tokens(in: sentence).joined(separator: " ")
    }
}
