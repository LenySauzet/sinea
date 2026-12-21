import Testing

@testable import SineaCore

struct MultitouchSwipeRecognizerTests {
    private static func fingers(at y: Float, x: Float = 0.5, count: Int = 3) -> [Point] {
        (0..<count).map { Point(x + Float($0) * 0.08, y) }
    }

    @Test func recognizesAThreeFingerSwipeDownOnce() {
        var recognizer = MultitouchSwipeRecognizer()
        #expect(recognizer.track(fingers: Self.fingers(at: 0.7), at: 0) == false)
        #expect(recognizer.track(fingers: Self.fingers(at: 0.65), at: 0.05) == false)
        #expect(recognizer.track(fingers: Self.fingers(at: 0.55), at: 0.1) == true)
        #expect(recognizer.track(fingers: Self.fingers(at: 0.4), at: 0.15) == false)
        #expect(recognizer.track(fingers: [], at: 0.2) == false)
        #expect(recognizer.track(fingers: Self.fingers(at: 0.7), at: 1) == false)
        #expect(recognizer.track(fingers: Self.fingers(at: 0.5), at: 1.1) == true)
    }

    @Test func ignoresASwipeUp() {
        var recognizer = MultitouchSwipeRecognizer()
        _ = recognizer.track(fingers: Self.fingers(at: 0.3), at: 0)
        #expect(recognizer.track(fingers: Self.fingers(at: 0.6), at: 0.1) == false)
    }

    @Test func ignoresTwoAndFourFingers() {
        var two = MultitouchSwipeRecognizer()
        _ = two.track(fingers: Self.fingers(at: 0.7, count: 2), at: 0)
        #expect(two.track(fingers: Self.fingers(at: 0.4, count: 2), at: 0.1) == false)
        var four = MultitouchSwipeRecognizer()
        _ = four.track(fingers: Self.fingers(at: 0.7, count: 4), at: 0)
        _ = four.track(fingers: Self.fingers(at: 0.65), at: 0.05)
        #expect(four.track(fingers: Self.fingers(at: 0.4), at: 0.1) == false)
    }

    @Test func ignoresAHorizontalSwipe() {
        var recognizer = MultitouchSwipeRecognizer()
        _ = recognizer.track(fingers: Self.fingers(at: 0.6, x: 0.2), at: 0)
        #expect(recognizer.track(fingers: Self.fingers(at: 0.47, x: 0.45), at: 0.1) == false)
    }

    @Test func ignoresASlowDrift() {
        var recognizer = MultitouchSwipeRecognizer()
        _ = recognizer.track(fingers: Self.fingers(at: 0.7), at: 0)
        #expect(recognizer.track(fingers: Self.fingers(at: 0.65), at: 0.5) == false)
        #expect(recognizer.track(fingers: Self.fingers(at: 0.4), at: 1) == false)
    }
}
