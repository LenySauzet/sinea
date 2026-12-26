import Foundation

public struct PracticeAttempt: Codable, Sendable, Equatable {
    public struct Miss: Codable, Sendable, Equatable {
        public let word: Int
        public let reading: String?

        public init(word: Int, reading: String?) {
            self.word = word
            self.reading = reading
        }
    }

    public let date: Date
    public let sentence: String
    public let accuracy: Double
    public let wordsPerMinute: Double
    public let seconds: Double
    public let misses: [Miss]

    public init(date: Date, sentence: String, accuracy: Double, wordsPerMinute: Double, seconds: Double, misses: [Miss]) {
        self.date = date
        self.sentence = sentence
        self.accuracy = accuracy
        self.wordsPerMinute = wordsPerMinute
        self.seconds = seconds
        self.misses = misses
    }

    public var isPerfect: Bool {
        misses.isEmpty && accuracy >= 1
    }

    public var words: [String] {
        sentence.split(separator: " ").map(String.init)
    }
}
