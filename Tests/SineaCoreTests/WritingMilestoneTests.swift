import Testing

@testable import SineaCore

struct WritingMilestoneTests {
    @Test func climbsTheLadderOfFamiliarLengths() {
        #expect(WritingMilestone.ladder(upTo: 999).last == nil)
        #expect(WritingMilestone.ladder(upTo: 1_000).last == .bookPages)
        #expect(WritingMilestone.ladder(upTo: 12_400).last == .shortStory)
        #expect(WritingMilestone.ladder(upTo: 89_999).last == .shortNovel)
        #expect(WritingMilestone.ladder(upTo: 90_000).last == .novels(1))
        #expect(WritingMilestone.ladder(upTo: 275_000).last == .novels(3))
    }

    @Test func listsEveryRungUpToATotal() {
        #expect(WritingMilestone.ladder(upTo: 6_000) == [.bookPages, .magazineArticle])
        #expect(WritingMilestone.ladder(upTo: 180_000).map(\.words) == [1_000, 5_000, 10_000, 40_000, 90_000, 180_000])
    }
}
