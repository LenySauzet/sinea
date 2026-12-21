import Testing

@testable import SineaCore

struct PolylineTests {
    @Test func resamplesAtEqualDistances() {
        let points = Polyline.resample([Point(0, 0), Point(1, 0), Point(1, 1), Point(3, 1)], count: 7)
        #expect(points.count == 7)
        #expect(points.first == Point(0, 0))
        #expect(points.last == Point(3, 1))
        #expect(abs(points[3].x - 1) < 0.001 && abs(points[3].y - 1) < 0.001)
    }

    @Test func resamplesASinglePoint() {
        #expect(Polyline.resample([Point(2, 2)], count: 4) == Array(repeating: Point(2, 2), count: 4))
    }

    @Test func findsKeysByPosition() {
        let layout = KeyboardLayout.make(.azerty)
        #expect(layout.key(at: Point(0.5, 0.5))?.letter == "a")
        #expect(layout.key(at: Point(4, 3.5))?.role == .space)
        #expect(layout.key(for: "m")?.center == Point(9.75, 1.5))
    }

    @Test func foldsWordsIntoKeyPaths() {
        #expect("Été".gesturePath == ["e", "t", "e"])
        #expect("belle".gesturePath == ["b", "e", "l", "e"])
        #expect("cœur".gesturePath == ["c", "o", "e", "u", "r"])
        #expect("aujourd'hui".gesturePath == Array("aujourdhui"))
    }

    @Test func tokenizesKeepingElisions() {
        #expect(Tokenizer.words(in: "Qu’il fait beau, l'été !") == ["qu'", "il", "fait", "beau", "l'", "été"])
    }
}
