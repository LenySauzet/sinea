import Testing

@testable import SineaCore

struct RestingHoldRecognizerTests {
    private static let resting = [Point(0.4, 0.5), Point(0.5, 0.5)]

    @Test func beginsOnceTwoFingersRestStill() {
        var recognizer = RestingHoldRecognizer(holdDuration: 0.3)
        #expect(recognizer.track(fingers: Self.resting, at: 0) == nil)
        #expect(recognizer.track(fingers: Self.resting, at: 0.2) == nil)
        #expect(recognizer.track(fingers: Self.resting, at: 0.31) == .began)
        guard case .moved(let delta) = recognizer.track(fingers: [Point(0.42, 0.5), Point(0.52, 0.5)], at: 0.4) else {
            Issue.record("expected a move")
            return
        }
        #expect(abs(delta.x - 0.02) < 1e-5)
        #expect(recognizer.track(fingers: [], at: 0.5) == .ended)
    }

    @Test func ignoresFingersThatAlreadySwiped() {
        var recognizer = RestingHoldRecognizer(holdDuration: 0.3)
        _ = recognizer.track(fingers: Self.resting, at: 0)
        _ = recognizer.track(fingers: [Point(0.3, 0.5), Point(0.4, 0.5)], at: 0.1)
        #expect(recognizer.track(fingers: [Point(0.3, 0.5), Point(0.4, 0.5)], at: 0.6) == nil)
        _ = recognizer.track(fingers: [], at: 0.7)
        _ = recognizer.track(fingers: Self.resting, at: 1)
        #expect(recognizer.track(fingers: Self.resting, at: 1.4) == .began)
    }

    @Test func doesNotJumpWhenAFingerLifts() {
        var recognizer = RestingHoldRecognizer(holdDuration: 0.3)
        _ = recognizer.track(fingers: Self.resting, at: 0)
        _ = recognizer.track(fingers: Self.resting, at: 0.4)
        #expect(recognizer.track(fingers: [Point(0.4, 0.5)], at: 0.5) == nil)
        guard case .moved(let delta) = recognizer.track(fingers: [Point(0.41, 0.5)], at: 0.6) else {
            Issue.record("expected a move")
            return
        }
        #expect(abs(delta.x - 0.01) < 1e-5)
    }
}
