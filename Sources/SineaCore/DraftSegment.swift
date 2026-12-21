public struct DraftSegment: Sendable, Hashable, Identifiable {
    public enum Kind: Sendable, Hashable {
        case word
        case mark
        case lineBreak
    }

    public let id: String
    public let text: String
    public let kind: Kind
    public let isSpaced: Bool
    public let range: Range<Int>

    public static func segments(of text: String) -> [DraftSegment] {
        var builder = SegmentBuilder()
        for character in text {
            builder.consume(character)
        }
        builder.flushWord()
        return builder.segments
    }

    public static func word(endingAt offset: Int, in text: String) -> DraftSegment? {
        segments(of: text).last { $0.kind == .word && $0.range.upperBound == offset }
    }
}

private struct SegmentBuilder {
    private static let wordJoiners: Set<Character> = ["'", "’", "-"]

    var segments: [DraftSegment] = []
    private var occurrences: [String: Int] = [:]
    private var word = ""
    private var wordStart = 0
    private var offset = 0
    private var pendingSpace = false

    mutating func consume(_ character: Character) {
        defer { offset += 1 }
        if character.isNewline {
            flushWord()
            append(String(character), kind: .lineBreak, start: offset)
            pendingSpace = false
        } else if character.isWhitespace {
            flushWord()
            pendingSpace = true
        } else if character.isLetter || character.isNumber || Self.wordJoiners.contains(character) {
            if word.isEmpty { wordStart = offset }
            word.append(character)
        } else {
            flushWord()
            append(String(character), kind: .mark, start: offset)
        }
    }

    mutating func flushWord() {
        guard !word.isEmpty else { return }
        append(word, kind: .word, start: wordStart)
        word = ""
    }

    private mutating func append(_ text: String, kind: DraftSegment.Kind, start: Int) {
        let occurrence = occurrences[text, default: 0]
        occurrences[text] = occurrence + 1
        segments.append(
            DraftSegment(
                id: "\(text)·\(occurrence)",
                text: text,
                kind: kind,
                isSpaced: pendingSpace && kind != .lineBreak,
                range: start..<start + text.count
            ))
        pendingSpace = false
    }
}
