import Foundation

public struct PracticeVerdict: Sendable, Equatable {
    public enum Mark: Sendable, Equatable {
        case matched
        case misread(as: String)
        case missed

        public var isMatched: Bool { self == .matched }
    }

    public struct Word: Sendable, Equatable {
        public let text: String
        public let mark: Mark
    }

    public let words: [Word]
    public let expected: Int
    public let matched: Int
    public let extra: Int
    public let seconds: Double

    public init(sentence: String, reading: [String], seconds: Double) {
        let chunks = sentence.split(separator: " ").map(String.init)
        let chunkTokens = chunks.map(LanguageModel.tokens(in:))
        let alignment = Self.align(reading, to: chunkTokens.flatMap(\.self))
        var cursor = 0
        words = zip(chunks, chunkTokens).map { chunk, tokens in
            let marks = Array(alignment.marks[cursor..<cursor + tokens.count])
            cursor += tokens.count
            return Word(text: chunk, mark: Self.mark(of: tokens, marked: marks))
        }
        expected = alignment.marks.count
        matched = alignment.marks.filter(\.isMatched).count
        extra = alignment.extra
        self.seconds = max(seconds, 0)
    }

    public var isPerfect: Bool {
        matched == expected && extra == 0
    }

    public var accuracy: Double {
        let attempted = expected + extra
        return attempted == 0 ? 0 : Double(matched) / Double(attempted)
    }

    public var wordsPerMinute: Double {
        seconds > 0 ? Double(matched) * 60 / seconds : 0
    }

    public func attempt(at date: Date) -> PracticeAttempt {
        let misses = words.indices.compactMap { index -> PracticeAttempt.Miss? in
            switch words[index].mark {
            case .matched: nil
            case .misread(let reading): PracticeAttempt.Miss(word: index, reading: reading)
            case .missed: PracticeAttempt.Miss(word: index, reading: nil)
            }
        }
        return PracticeAttempt(
            date: date, sentence: words.map(\.text).joined(separator: " "), accuracy: accuracy, wordsPerMinute: wordsPerMinute,
            seconds: seconds, misses: misses)
    }

    private static func mark(of tokens: [String], marked marks: [Mark]) -> Mark {
        if marks.allSatisfy(\.isMatched) { return .matched }
        if marks.allSatisfy({ $0 == .missed }) { return .missed }
        let reading = zip(tokens, marks).compactMap { token, mark -> String? in
            switch mark {
            case .matched: token
            case .misread(let reading): reading
            case .missed: nil
            }
        }
        return .misread(as: reading.joined(separator: " "))
    }

    private static func align(_ read: [String], to expected: [String]) -> (marks: [Mark], extra: Int) {
        var cost = Array(repeating: Array(repeating: 0.0, count: read.count + 1), count: expected.count + 1)
        for i in 0...expected.count { cost[i][0] = Double(i) }
        for j in 0...read.count { cost[0][j] = Double(j) }
        for i in stride(from: 1, through: expected.count, by: 1) {
            for j in stride(from: 1, through: read.count, by: 1) {
                cost[i][j] = min(
                    cost[i - 1][j - 1] + difference(expected[i - 1], read[j - 1]), cost[i - 1][j] + 1, cost[i][j - 1] + 1)
            }
        }
        var marks: [Mark] = []
        var extra = 0
        var i = expected.count
        var j = read.count
        while i > 0 || j > 0 {
            if i > 0, j > 0, reaches(cost[i][j], from: cost[i - 1][j - 1] + difference(expected[i - 1], read[j - 1])) {
                marks.append(expected[i - 1] == read[j - 1] ? .matched : .misread(as: read[j - 1]))
                i -= 1
                j -= 1
            } else if i > 0, reaches(cost[i][j], from: cost[i - 1][j] + 1) {
                marks.append(.missed)
                i -= 1
            } else {
                extra += 1
                j -= 1
            }
        }
        return (marks.reversed(), extra)
    }

    private static func difference(_ expected: String, _ read: String) -> Double {
        guard expected != read else { return 0 }
        let letters = Array(expected)
        return Double(letters.editDistance(to: Array(read))) / Double(max(letters.count, read.count))
    }

    private static func reaches(_ cost: Double, from path: Double) -> Bool {
        abs(cost - path) < 1e-9
    }
}
