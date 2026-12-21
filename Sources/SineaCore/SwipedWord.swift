import Foundation

public struct SwipedWord: Sendable, Equatable {
    private static let trimmedPunctuation = CharacterSet.punctuationCharacters.subtracting(CharacterSet(charactersIn: "'-"))

    public var word: String
    public var readings: [String]

    public init(word: String, readings: [String]) {
        self.word = word
        self.readings = readings
    }

    public static func uncertain(in text: String, among swiped: [SwipedWord], lookahead: Int = 4) -> [SwipedWord] {
        let tokens = text.split(whereSeparator: \.isWhitespace).map(normalized).filter { !$0.isEmpty }
        var cursor = swiped.startIndex
        var position = 0
        var found: [SwipedWord] = []
        while position < tokens.count {
            let window = swiped[cursor..<min(cursor + lookahead, swiped.endIndex)]
            guard let index = window.firstIndex(where: { $0.matches(tokens, at: position) }) else {
                position += 1
                continue
            }
            let candidate = swiped[index]
            let length = candidate.tokens.count
            cursor = index + 1
            if !candidate.readings.isEmpty {
                found.append(SwipedWord(word: tokens[position..<position + length].joined(separator: " "), readings: candidate.readings))
            }
            position += length
        }
        return found
    }

    public static func flowed(_ best: [String], alternatives: [[String]]) -> [SwipedWord] {
        var spans: [Range<Int>: [String]] = [:]
        for alternative in alternatives where alternative != best {
            let prefix = zip(best, alternative).prefix { $0 == $1 }.count
            let room = min(best.count, alternative.count) - prefix
            let suffix = zip(best.reversed(), alternative.reversed()).prefix { $0 == $1 }.prefix(room).count
            let span = prefix..<best.count - suffix
            let reading = alternative[prefix..<alternative.count - suffix].joined(separator: " ")
            guard !span.isEmpty, !reading.isEmpty else { continue }
            if !spans[span, default: []].contains(reading) { spans[span, default: []].append(reading) }
        }
        var entries: [SwipedWord] = []
        var position = 0
        let ordered = spans.sorted { ($0.key.lowerBound, $0.key.count) < ($1.key.lowerBound, $1.key.count) }
        while position < best.count {
            if let (span, readings) = ordered.first(where: { $0.key.lowerBound == position }) {
                entries.append(SwipedWord(word: best[span].joined(separator: " "), readings: readings))
                position = span.upperBound
            } else {
                entries.append(SwipedWord(word: best[position], readings: []))
                position += 1
            }
        }
        return entries
    }

    private var tokens: [String] {
        word.split(whereSeparator: \.isWhitespace).map(Self.normalized)
    }

    private func matches(_ text: [String], at position: Int) -> Bool {
        let own = tokens
        guard !own.isEmpty, position + own.count <= text.count else { return false }
        return Array(text[position..<position + own.count]) == own
    }

    private static func normalized(_ word: some StringProtocol) -> String {
        word.lowercased()
            .replacingOccurrences(of: "’", with: "'")
            .trimmingCharacters(in: trimmedPunctuation)
    }
}
