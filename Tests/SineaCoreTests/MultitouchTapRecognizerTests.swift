import Testing

@testable import SineaCore

struct MultitouchTapRecognizerTests {
    @Test func recognizesAQuickTwoFingerTap() {
        var recognizer = MultitouchTapRecognizer()
        #expect(recognizer.track(fingers: [Point(0.4, 0.5)], at: 0) == nil)
        #expect(recognizer.track(fingers: [Point(0.4, 0.5), Point(0.5, 0.5)], at: 0.02) == nil)
        #expect(recognizer.track(fingers: [Point(0.4, 0.5), Point(0.5, 0.51)], at: 0.08) == nil)
        #expect(recognizer.track(fingers: [], at: 0.12) == 2)
    }

    @Test func recognizesRepeatedTaps() {
        var recognizer = MultitouchTapRecognizer()
        for start in stride(from: 0.0, to: 1, by: 0.2) {
            _ = recognizer.track(fingers: [Point(0.4, 0.5), Point(0.5, 0.5)], at: start)
            #expect(recognizer.track(fingers: [], at: start + 0.08) == 2)
        }
    }

    @Test func countsThreeFingers() {
        var recognizer = MultitouchTapRecognizer()
        _ = recognizer.track(fingers: [Point(0.3, 0.5), Point(0.4, 0.5), Point(0.5, 0.5)], at: 0)
        #expect(recognizer.track(fingers: [], at: 0.1) == 3)
    }

    @Test func ignoresSingleFingerTaps() {
        var recognizer = MultitouchTapRecognizer()
        _ = recognizer.track(fingers: [Point(0.4, 0.5)], at: 0)
        #expect(recognizer.track(fingers: [], at: 0.1) == nil)
    }

    @Test func ignoresAScroll() {
        var recognizer = MultitouchTapRecognizer()
        _ = recognizer.track(fingers: [Point(0.4, 0.3), Point(0.5, 0.3)], at: 0)
        _ = recognizer.track(fingers: [Point(0.4, 0.6), Point(0.5, 0.6)], at: 0.1)
        #expect(recognizer.track(fingers: [], at: 0.15) == nil)
    }

    @Test func ignoresARestingTouch() {
        var recognizer = MultitouchTapRecognizer()
        _ = recognizer.track(fingers: [Point(0.4, 0.5), Point(0.5, 0.5)], at: 0)
        #expect(recognizer.track(fingers: [], at: 0.8) == nil)
    }
}
