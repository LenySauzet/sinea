import AppKit
import SineaCore

struct DraftGeometry {
    private struct Placed {
        let segment: DraftSegment
        let frame: CGRect
    }

    private static let sameLineTolerance: CGFloat = 1

    private let placed: [Placed]
    private let textLength: Int

    init(segments: [DraftSegment], frames: [Range<Int>: CGRect], textLength: Int) {
        placed = segments.compactMap { segment in
            guard segment.kind != .lineBreak, let frame = frames[segment.range] else { return nil }
            return Placed(segment: segment, frame: frame)
        }
        self.textLength = textLength
    }

    var lineCenters: [CGFloat] {
        Set(placed.map { ($0.frame.midY * 2).rounded() / 2 }).sorted()
    }

    func offset(at point: CGPoint) -> Int {
        var best = (distance: CGFloat.infinity, offset: textLength)
        for item in line(nearest: point.y) {
            for (count, advance) in TextAdvance.offsets(in: item.segment.text).enumerated() {
                let distance = abs(point.x - (item.frame.minX + advance))
                if distance < best.distance { best = (distance, item.segment.range.lowerBound + count) }
            }
        }
        return best.offset
    }

    func lineEdge(nearest y: CGFloat, forward: Bool) -> Int? {
        let ranges = line(nearest: y).map(\.segment.range)
        return forward ? ranges.map(\.upperBound).max() : ranges.map(\.lowerBound).min()
    }

    func position(of offset: Int) -> CGPoint? {
        if let item = placed.first(where: { $0.segment.range.lowerBound <= offset && offset <= $0.segment.range.upperBound }) {
            let advance = TextAdvance.offset(to: offset - item.segment.range.lowerBound, in: item.segment.text)
            return CGPoint(x: item.frame.minX + advance, y: item.frame.midY)
        }
        if let item = placed.first(where: { $0.segment.range.lowerBound >= offset }) {
            return CGPoint(x: item.frame.minX, y: item.frame.midY)
        }
        return placed.last.map { CGPoint(x: $0.frame.maxX, y: $0.frame.midY) }
    }

    func selectionLines(for selection: Range<Int>, inset: CGFloat) -> [CGRect] {
        var lines: [CGRect] = []
        for item in placed where item.segment.range.overlaps(selection) {
            let text = item.segment.text
            let start = TextAdvance.offset(to: max(selection.lowerBound - item.segment.range.lowerBound, 0), in: text)
            let end = TextAdvance.offset(to: min(selection.upperBound - item.segment.range.lowerBound, text.count), in: text)
            let piece = CGRect(
                x: item.frame.minX + start - inset, y: item.frame.minY - 1, width: end - start + 2 * inset, height: item.frame.height + 2)
            if let index = lines.firstIndex(where: { abs($0.midY - piece.midY) < Self.sameLineTolerance }) {
                lines[index] = lines[index].union(piece)
            } else {
                lines.append(piece)
            }
        }
        return lines
    }

    private func line(nearest y: CGFloat) -> [Placed] {
        guard let nearest = placed.min(by: { Self.verticalGap(y, $0.frame) < Self.verticalGap(y, $1.frame) }) else { return [] }
        return placed.filter { abs($0.frame.midY - nearest.frame.midY) < Self.sameLineTolerance }
    }

    private static func verticalGap(_ y: CGFloat, _ frame: CGRect) -> CGFloat {
        y < frame.minY ? frame.minY - y : max(y - frame.maxY, 0)
    }
}
