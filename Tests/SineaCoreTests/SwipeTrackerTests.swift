import Testing

@testable import SineaCore

struct SwipeTrackerTests {
    @Test func firesOnceWhenTheFingersTravelFarEnoughVertically() {
        var tracker = SwipeTracker(verticalThreshold: 40)
        tracker.begin()
        #expect(tracker.track(rightward: 2, upward: 20) == nil)
        #expect(tracker.track(rightward: 1, upward: 25) == .up)
        #expect(tracker.track(rightward: 0, upward: 30) == nil)
    }

    @Test func detectsADownwardSwipe() {
        var tracker = SwipeTracker(verticalThreshold: 40)
        tracker.begin()
        #expect(tracker.track(rightward: 0, upward: -50) == .down)
    }

    @Test func firesOnceForAHorizontalSwipe() {
        var tracker = SwipeTracker(horizontalThreshold: 30)
        tracker.begin()
        #expect(tracker.track(rightward: -12, upward: 1) == nil)
        #expect(tracker.track(rightward: -20, upward: 0) == .left)
        #expect(tracker.track(rightward: -40, upward: 0) == nil)
        tracker.begin()
        #expect(tracker.track(rightward: 35, upward: 0) == .right)
    }

    @Test func locksOntoTheFirstDominantAxis() {
        var tracker = SwipeTracker(verticalThreshold: 40, horizontalThreshold: 30)
        tracker.begin()
        _ = tracker.track(rightward: 12, upward: 0)
        #expect(tracker.track(rightward: 0, upward: 60) == nil)
    }
}
