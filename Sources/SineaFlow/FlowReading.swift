public struct FlowReading: Sendable, Equatable {
    public let candidates: [FlowCandidate]
    public let pendingLetters: String

    public static let empty = FlowReading(candidates: [], pendingLetters: "")

    public init(candidates: [FlowCandidate], pendingLetters: String) {
        self.candidates = candidates
        self.pendingLetters = pendingLetters
    }

    public var best: [String] { candidates.first?.words ?? [] }
    public var mayBeOneWord: Bool { candidates.contains { $0.words.count == 1 } }
}
