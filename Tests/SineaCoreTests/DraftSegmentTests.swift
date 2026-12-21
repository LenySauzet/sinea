import Testing

@testable import SineaCore

struct DraftSegmentTests {
    @Test func separatesWordsMarksAndLineBreaks() {
        let segments = DraftSegment.segments(of: "Bonjour, toi.\nOui « ok »")
        #expect(segments.map(\.text) == ["Bonjour", ",", "toi", ".", "\n", "Oui", "«", "ok", "»"])
        #expect(segments.map(\.kind) == [.word, .mark, .word, .mark, .lineBreak, .word, .mark, .word, .mark])
        #expect(segments.map(\.isSpaced) == [false, false, true, false, false, false, true, true, true])
    }

    @Test func keepsElisionsAndCompoundsTogether() {
        let segments = DraftSegment.segments(of: "qu'il est peut-être là")
        #expect(segments.map(\.text) == ["qu'il", "est", "peut-être", "là"])
    }

    @Test func keepsIdentitiesWhenAWordIsInsertedEarlier() {
        let before = DraftSegment.segments(of: "salut toi et toi")
        let after = DraftSegment.segments(of: "salut à toi et toi")
        #expect(before.map(\.id) == ["salut·0", "toi·0", "et·0", "toi·1"])
        #expect(Set(before.map(\.id)).isSubset(of: Set(after.map(\.id))))
    }
}
