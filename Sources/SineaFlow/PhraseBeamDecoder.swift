import Foundation

public struct PhraseBeamDecoder: Sendable {
    typealias WordID = CompactLanguageModel.WordID

    private let languageModel: CompactLanguageModel
    private let trie: GestureTrie
    private let weights: Weights

    public init(languageModel: CompactLanguageModel, trie: GestureTrie, weights: Weights = Weights()) {
        self.languageModel = languageModel
        self.trie = trie
        self.weights = weights
    }

    public func decode(_ logProbabilities: [[Float]], before context: [String] = [], finishing: Bool, limit: Int = 5) -> FlowReading {
        let threshold = finishing ? weights.pruning : weights.livePruning
        let keys = logProbabilities.map { frame in (1..<frame.count).filter { frame[$0] > threshold } }
        let frames = logProbabilities.map { Self.softened($0, by: weights.temperature) }
        var search = Search(decoder: self, prior: context.map(languageModel.identifier(of:)))
        let beam = search.run(frames, keys: keys)
        return search.reading(of: beam, finishing: finishing, limit: limit)
    }

    private static func softened(_ frame: [Float], by temperature: Float) -> [Float] {
        guard temperature != 1 else { return frame }
        let scaled = frame.map { $0 / temperature }
        let total = scaled.reduce(-Float.infinity, logSum)
        return scaled.map { $0 - total }
    }

    private struct Hypothesis {
        var sequence: WordSequences.ID
        var node: GestureTrie.Node
        var language: Float
        var blank: Float
        var emitted: Float

        var identity: UInt64 { packed(sequence, node) }
        var everything: Float { logSum(blank, emitted) }
    }

    private struct Closing {
        let sequence: WordSequences.ID
        let language: Float
    }

    private struct Search {
        let decoder: PhraseBeamDecoder
        let prior: [WordID]
        var sequences = WordSequences()
        var scores: [UInt64: Float] = [:]

        init(decoder: PhraseBeamDecoder, prior: [WordID]) {
            self.decoder = decoder
            self.prior = prior
        }

        mutating func language(_ word: WordID, after sequence: WordSequences.ID) -> Float {
            let key = packed(sequence, word)
            if let cached = scores[key] { return cached }
            let context = sequences.context(of: sequence, after: prior, length: CompactLanguageModel.order - 1)
            let value = decoder.languageModel.score(word, after: context)
            scores[key] = value
            return value
        }

        mutating func closings(of hypothesis: Hypothesis) -> [Closing] {
            decoder.trie.words(at: hypothesis.node).map { word in
                let gain = decoder.weights.language * language(word, after: hypothesis.sequence) + decoder.weights.wordBonus
                return Closing(sequence: sequences.appending(word, to: hypothesis.sequence), language: hypothesis.language + gain)
            }
        }

        func total(_ hypothesis: Hypothesis) -> Float {
            let weights = decoder.weights
            let partial =
                hypothesis.node == GestureTrie.root
                ? 0 : weights.lookahead * weights.language * decoder.trie.bestScore(below: hypothesis.node)
            return hypothesis.everything + hypothesis.language + partial
        }

        mutating func run(_ frames: [[Float]], keys: [[Int]]) -> [Hypothesis] {
            let trie = decoder.trie
            var beam = [Hypothesis(sequence: WordSequences.empty, node: GestureTrie.root, language: 0, blank: 0, emitted: -.infinity)]
            var following: [Hypothesis] = []
            var positions: [UInt64: Int] = [:]

            func add(_ candidate: Hypothesis, blank: Float, emitted: Float) {
                if let index = positions[candidate.identity] {
                    following[index].blank = logSum(following[index].blank, blank)
                    following[index].emitted = logSum(following[index].emitted, emitted)
                } else {
                    var fresh = candidate
                    fresh.blank = blank
                    fresh.emitted = emitted
                    positions[candidate.identity] = following.count
                    following.append(fresh)
                }
            }

            for (frame, keys) in zip(frames, keys) {
                following.removeAll(keepingCapacity: true)
                positions.removeAll(keepingCapacity: true)
                for hypothesis in beam {
                    let everything = hypothesis.everything
                    let last = trie.lastKey(of: hypothesis.node)
                    add(hypothesis, blank: everything + frame[0], emitted: -.infinity)
                    if let last {
                        add(hypothesis, blank: -.infinity, emitted: hypothesis.emitted + frame[Int(last) + 1])
                    }
                    let ends = !trie.words(at: hypothesis.node).isEmpty
                    var closings: [Closing]?
                    for index in keys {
                        let key = UInt8(index - 1)
                        guard key != last else { continue }
                        let emission = everything + frame[index]
                        if let child = trie.child(of: hypothesis.node, key: key) {
                            var next = hypothesis
                            next.node = child
                            add(next, blank: -.infinity, emitted: emission)
                        }
                        guard ends else { continue }
                        if closings == nil { closings = self.closings(of: hypothesis) }
                        let start = trie.child(of: GestureTrie.root, key: key)
                        let shared = last.flatMap { trie.child(of: GestureTrie.root, key: $0) }.flatMap { trie.child(of: $0, key: key) }
                        for closing in closings ?? [] {
                            if let start {
                                add(
                                    Hypothesis(sequence: closing.sequence, node: start, language: closing.language, blank: 0, emitted: 0),
                                    blank: -.infinity, emitted: emission)
                            }
                            if let shared {
                                add(
                                    Hypothesis(sequence: closing.sequence, node: shared, language: closing.language, blank: 0, emitted: 0),
                                    blank: -.infinity, emitted: emission)
                            }
                        }
                    }
                }
                let ranked = following.map { ($0, total($0)) }.sorted { $0.1 > $1.1 }
                beam = ranked.prefix(decoder.weights.beamWidth).map(\.0)
            }
            return beam
        }

        mutating func reading(of beam: [Hypothesis], finishing: Bool, limit: Int) -> FlowReading {
            var results: [(score: Float, sequence: WordSequences.ID, node: GestureTrie.Node)] = []
            for hypothesis in beam {
                if finishing {
                    for closing in closings(of: hypothesis) {
                        let ending = decoder.weights.language * language(CompactLanguageModel.boundary, after: closing.sequence)
                        results.append((hypothesis.everything + closing.language + ending, closing.sequence, GestureTrie.root))
                    }
                } else {
                    results.append((total(hypothesis), hypothesis.sequence, hypothesis.node))
                }
            }
            results.sort { $0.score > $1.score }
            var seen = Set<WordSequences.ID>()
            var candidates: [FlowCandidate] = []
            for result in results where seen.insert(result.sequence).inserted {
                let words = sequences.words(in: result.sequence).compactMap(decoder.languageModel.word(for:))
                candidates.append(FlowCandidate(words: words, score: result.score))
                if candidates.count == limit { break }
            }
            let pending = results.first.map { decoder.trie.path(to: $0.node) } ?? []
            return FlowReading(candidates: candidates, pendingLetters: String(pending.map(GestureTrie.letter(for:))))
        }
    }
}

private func logSum(_ a: Float, _ b: Float) -> Float {
    if a == -.infinity { return b }
    if b == -.infinity { return a }
    let high = max(a, b)
    return high + log(exp(a - high) + exp(b - high))
}
