import Testing

@testable import SineaCore

struct WritingMilestoneTests {
    @Test func translatesWordsIntoTheLargestReachedMilestone() {
        #expect(WritingMilestone.reached(by: 249) == nil)
        #expect(WritingMilestone.reached(by: 250) == .page)
        #expect(WritingMilestone.equivalent(of: 3_000)?.milestone == .essay)
        #expect(WritingMilestone.equivalent(of: 3_000)?.count == 2)
        #expect(WritingMilestone.equivalent(of: 160_000)?.milestone == .novel)
        #expect(WritingMilestone.equivalent(of: 160_000)?.count == 2)
    }

    @Test func measuresProgressTowardTheNextMilestone() {
        #expect(WritingMilestone.next(after: 0) == .page)
        #expect(WritingMilestone.progress(towardNextAfter: 125) == 0.5)
        #expect(WritingMilestone.progress(towardNextAfter: 875) == 0.5)
        #expect(WritingMilestone.next(after: 80_000) == nil)
        #expect(WritingMilestone.progress(towardNextAfter: 80_000) == nil)
    }
}
