import Testing

@testable import SineaCore

struct WritingMilestoneTests {
    @Test func climbsTheLadderOfFamiliarLengths() {
        #expect(WritingMilestone.reached(by: 999) == nil)
        #expect(WritingMilestone.reached(by: 1_000) == .bookPages)
        #expect(WritingMilestone.reached(by: 12_400) == .shortStory)
        #expect(WritingMilestone.reached(by: 89_999) == .shortNovel)
        #expect(WritingMilestone.reached(by: 90_000) == .novels(1))
        #expect(WritingMilestone.reached(by: 275_000) == .novels(3))
    }

    @Test func listsEveryRungUpToATotal() {
        #expect(WritingMilestone.ladder(upTo: 6_000) == [.bookPages, .magazineArticle])
        #expect(WritingMilestone.ladder(upTo: 180_000).map(\.words) == [1_000, 5_000, 10_000, 40_000, 90_000, 180_000])
    }
}
