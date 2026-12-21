import CoreGraphics
import SineaCore
import Testing

@testable import Sinea

struct DraftGeometryTests {
    private static let text = "ab cd\nef"
    private static let lineHeight: CGFloat = 21

    private let geometry: DraftGeometry
    private let cdStart: CGFloat

    init() {
        let segments = DraftSegment.segments(of: Self.text)
        let ab = TextAdvance.offset(to: 2, in: "ab")
        cdStart = ab + 4
        let frames: [Range<Int>: CGRect] = [
            0..<2: CGRect(x: 0, y: 0, width: ab, height: Self.lineHeight),
            3..<5: CGRect(x: cdStart, y: 0, width: TextAdvance.offset(to: 2, in: "cd"), height: Self.lineHeight),
            6..<8: CGRect(x: 0, y: Self.lineHeight, width: TextAdvance.offset(to: 2, in: "ef"), height: Self.lineHeight),
        ]
        geometry = DraftGeometry(segments: segments, frames: frames, textLength: Self.text.count)
    }

    @Test func listsEachLineCenterOnce() {
        #expect(geometry.lineCenters == [10.5, 31.5])
    }

    @Test func resolvesPointsToTheNearestCharacterBoundary() {
        #expect(geometry.offset(at: CGPoint(x: -20, y: 10)) == 0)
        #expect(geometry.offset(at: CGPoint(x: 1000, y: 10)) == 5)
        #expect(geometry.offset(at: CGPoint(x: cdStart + 1, y: 10)) == 3)
        #expect(geometry.offset(at: CGPoint(x: 0, y: 30)) == 6)
        #expect(geometry.offset(at: CGPoint(x: 1000, y: 500)) == 8)
    }

    @Test func findsBothEdgesOfALine() {
        #expect(geometry.lineEdge(nearest: 10, forward: false) == 0)
        #expect(geometry.lineEdge(nearest: 10, forward: true) == 5)
        #expect(geometry.lineEdge(nearest: 30, forward: true) == 8)
    }

    @Test func locatesOffsetsInsideAndBetweenSegments() {
        #expect(geometry.position(of: 4) == CGPoint(x: cdStart + TextAdvance.offset(to: 1, in: "cd"), y: 10.5))
        #expect(geometry.position(of: 0) == CGPoint(x: 0, y: 10.5))
        #expect(geometry.position(of: 8)?.y == 31.5)
    }

    @Test func mergesSelectedPiecesPerLine() {
        let lines = geometry.selectionLines(for: 1..<7, inset: 0)
        #expect(lines.count == 2)
        #expect(lines[0].minX == TextAdvance.offset(to: 1, in: "ab"))
        #expect(lines[0].maxX == cdStart + TextAdvance.offset(to: 2, in: "cd"))
        #expect(lines[1].width == TextAdvance.offset(to: 1, in: "ef"))
    }

    @Test func fallsBackToTheEndWithoutFrames() {
        let empty = DraftGeometry(segments: DraftSegment.segments(of: Self.text), frames: [:], textLength: Self.text.count)
        #expect(empty.offset(at: .zero) == Self.text.count)
        #expect(empty.lineCenters.isEmpty)
        #expect(empty.position(of: 0) == nil)
    }

    @Test func measuresEveryGraphemeBoundary() {
        let text = "a👍🏽b"
        let offsets = TextAdvance.offsets(in: text)
        #expect(offsets.count == text.count + 1)
        #expect(offsets.first == 0)
        #expect(offsets == (0...text.count).map { TextAdvance.offset(to: $0, in: text) })
        #expect(zip(offsets, offsets.dropFirst()).allSatisfy { $0 < $1 })
    }
}
