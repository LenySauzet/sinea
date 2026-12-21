import SineaCore

public final class FlowRecognizer: Sendable {
    private static let liveCandidates = 3
    private static let finalCandidates = 8

    private let network: FlowNetwork
    private let decoder: PhraseBeamDecoder

    public init(network: FlowNetwork, languageModel: CompactLanguageModel, weights: PhraseBeamDecoder.Weights = .init()) {
        self.network = network
        decoder = PhraseBeamDecoder(languageModel: languageModel, trie: GestureTrie(languageModel: languageModel), weights: weights)
    }

    public func read(_ strokes: [[Point]], before context: [String], finishing: Bool) throws -> FlowReading {
        let frames = try network.logProbabilities(for: strokes)
        guard !frames.isEmpty else { return .empty }
        return decoder.decode(frames, before: context, finishing: finishing, limit: finishing ? Self.finalCandidates : Self.liveCandidates)
    }
}
