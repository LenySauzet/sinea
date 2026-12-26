public struct PracticeSession: Sendable, Equatable {
    public let attempts: [PracticeAttempt]

    public init(attempts: [PracticeAttempt]) {
        self.attempts = attempts
    }

    public var accuracy: Double {
        attempts.isEmpty ? 0 : attempts.map(\.accuracy).reduce(0, +) / Double(attempts.count)
    }

    public var wordsPerMinute: Double {
        attempts.isEmpty ? 0 : attempts.map(\.wordsPerMinute).reduce(0, +) / Double(attempts.count)
    }

    public var perfect: Int {
        attempts.filter(\.isPerfect).count
    }
}
