public struct WordChoice: Sendable, Equatable {
    public let index: Int
    public let alternatives: [String]
    public let margin: Float

    public var isOpen: Bool { alternatives.count > 1 }
}

extension FlowReading {
    public var choices: [WordChoice] {
        guard let best = candidates.first else { return [] }
        return best.words.indices.map { index in
            var alternatives = [best.words[index]]
            var margin = Float.infinity
            for candidate in candidates.dropFirst() where candidate.words.count == best.words.count {
                let word = candidate.words[index]
                guard !alternatives.contains(word) else { continue }
                alternatives.append(word)
                margin = min(margin, best.score - candidate.score)
            }
            return WordChoice(index: index, alternatives: alternatives, margin: margin)
        }
    }

    public var mostUncertainChoice: WordChoice? {
        choices.filter(\.isOpen).min { $0.margin < $1.margin }
    }
}
