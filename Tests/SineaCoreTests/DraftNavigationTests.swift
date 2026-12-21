import Testing

@testable import SineaCore

struct DraftNavigationTests {
    @Test func locatesSegments() {
        let segments = DraftSegment.segments(of: "Oui, toi")
        #expect(segments.map(\.range) == [0..<3, 3..<4, 5..<8])
    }

    @Test func findsTheWordBeforeAnOffset() {
        #expect(DraftSegment.word(endingAt: 7, in: "Bonjour, toi")?.text == "Bonjour")
        #expect(DraftSegment.word(endingAt: 8, in: "Bonjour, toi") == nil)
    }
}
