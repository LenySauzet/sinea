import Testing

@testable import SineaCore

struct KeyboardLayoutTests {
    private let layout = KeyboardLayout.make(.azerty)

    @Test func findsTheLettersNearAPoint() {
        let center = layout.key(for: "g")!.center
        #expect(Set(layout.letters(near: center, within: 0.5)) == ["g"])
        #expect(Set(layout.letters(near: center, within: 1.1)).isSuperset(of: ["f", "g", "h"]))
    }

    @Test func fallsBackOnTheClosestLetter() {
        #expect(layout.letters(near: Point(-3, 0.5), within: 0.5) == ["a"])
    }

    @Test func tracesAWordThroughItsKeys() {
        let trace = layout.trace(for: "le")
        #expect(trace.first == layout.key(for: "l")?.center)
        #expect(trace.last == layout.key(for: "e")?.center)
        #expect(layout.trace(for: "a") == [layout.key(for: "a")!.center])
    }

    @Test func averagesFingers() {
        #expect([Point(0, 0), Point(2, 4)].centroid == Point(1, 2))
    }
}
