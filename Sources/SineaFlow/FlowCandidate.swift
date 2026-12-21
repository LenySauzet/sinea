public struct FlowCandidate: Sendable, Equatable {
    public let words: [String]
    public let score: Float

    public init(words: [String], score: Float) {
        self.words = words
        self.score = score
    }
}
