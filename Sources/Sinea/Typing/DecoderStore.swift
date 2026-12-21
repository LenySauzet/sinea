import Foundation
import SineaCore
import SineaFlow

final class DecoderStore {
    private struct FlowParts: Sendable {
        let network: FlowNetwork
        let languageModel: CompactLanguageModel
        let weights: PhraseBeamDecoder.Weights
    }

    private var decoders: [Language: GestureDecoder] = [:]
    private var lexicons: [Language: Lexicon] = [:]
    private var frenchAzertyRecognizer: FlowRecognizer?
    private var loading: Task<Void, Never>?
    private var flowLoading: Task<Void, Never>?
    private var flowParts: FlowParts?
    private var flowVocabulary: Set<String>?

    func decoder(for language: Language) -> GestureDecoder? {
        decoders[language]
    }

    func lexicon(for language: Language) -> Lexicon? {
        lexicons[language]
    }

    func flowRecognizer(for language: Language, layout: LayoutID) -> FlowRecognizer? {
        language == .french && layout == .azerty ? frenchAzertyRecognizer : nil
    }

    func loadFlow(vocabulary: Set<String>) {
        let previous = flowLoading
        flowLoading = Task {
            await previous?.value
            if flowParts == nil { flowParts = await Self.loadFlowParts() }
            guard let parts = flowParts else { return }
            let added = Set(vocabulary.map { $0.lowercased() }.filter { parts.languageModel.identifiers[$0] == nil })
            guard added != flowVocabulary else { return }
            flowVocabulary = added
            frenchAzertyRecognizer = await Self.makeFlowRecognizer(parts, vocabulary: added)
        }
    }

    func load(layout: LayoutID, customWords: [String]) {
        loading?.cancel()
        loading = Task {
            for language in Language.allCases {
                let loaded = await Self.makeDecoder(language: language, layout: layout, customWords: customWords)
                guard !Task.isCancelled else { return }
                decoders[language] = loaded?.decoder
                lexicons[language] = loaded?.lexicon
            }
        }
    }

    @concurrent
    private nonisolated static func makeDecoder(language: Language, layout: LayoutID, customWords: [String]) async -> (
        decoder: GestureDecoder, lexicon: Lexicon
    )? {
        guard
            let url = Bundle.main.url(forResource: language.rawValue, withExtension: "txt", subdirectory: "Lexicons"),
            let frequencyList = try? String(contentsOf: url, encoding: .utf8)
        else { return nil }
        let lexicon = Lexicon(language: language, frequencyList: frequencyList)
            .addingElisions()
            .adding(customWords: customWords)
        return (GestureDecoder(layout: .make(layout), lexicon: lexicon), lexicon)
    }

    @concurrent
    private nonisolated static func loadFlowParts() async -> FlowParts? {
        guard
            let model = Bundle.main.url(forResource: "FlowDecoder", withExtension: "mlmodelc", subdirectory: "Flow"),
            let language = Bundle.main.url(forResource: "language-fr", withExtension: "glm", subdirectory: "Flow"),
            let network = try? FlowNetwork(contentsOf: model),
            let languageModel = try? CompactLanguageModel(contentsOf: language)
        else { return nil }
        let weights = Bundle.main.url(forResource: "weights", withExtension: "json", subdirectory: "Flow")
            .flatMap { try? JSONDecoder().decode(PhraseBeamDecoder.Weights.self, from: Data(contentsOf: $0)) }
        return FlowParts(network: network, languageModel: languageModel, weights: weights ?? .init())
    }

    @concurrent
    private nonisolated static func makeFlowRecognizer(_ parts: FlowParts, vocabulary: Set<String>) async -> FlowRecognizer {
        FlowRecognizer(network: parts.network, languageModel: parts.languageModel.adding(vocabulary), weights: parts.weights)
    }
}
