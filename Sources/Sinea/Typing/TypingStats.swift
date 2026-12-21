struct TypingStats: Codable, Equatable {
    private static let minimumTypingSeconds = 30.0
    private static let minimumTracedWords = 20

    var words = 0
    var typingSeconds = 0.0
    var tracedWords = 0
    var correctedWords = 0

    var wordsPerMinute: Int? {
        typingSeconds >= Self.minimumTypingSeconds ? Int((Double(words) / (typingSeconds / 60)).rounded()) : nil
    }

    var firstTryRate: Double? {
        tracedWords >= Self.minimumTracedWords ? 1 - Double(correctedWords) / Double(tracedWords) : nil
    }
}
