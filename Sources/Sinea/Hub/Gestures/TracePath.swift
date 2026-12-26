import CoreGraphics

nonisolated struct TracePath: Sendable {
    static let samplesPerSegment = 24
    private static let dwell = 0.35
    private static let cruise = 0.3

    let points: [CGPoint]
    let lengths: [CGFloat]
    let stops: [CGFloat]
    let beats: [Double]

    init(through anchors: [CGPoint]) {
        var dense: [CGPoint] = []
        var anchorIndices: [Int] = []
        for index in 0..<max(anchors.count - 1, 0) {
            let p1 = anchors[index]
            let p2 = anchors[index + 1]
            let p0 = index > 0 ? anchors[index - 1] : CGPoint(x: 2 * p1.x - p2.x, y: 2 * p1.y - p2.y)
            let p3 = index + 2 < anchors.count ? anchors[index + 2] : CGPoint(x: 2 * p2.x - p1.x, y: 2 * p2.y - p1.y)
            anchorIndices.append(dense.count)
            for step in 0..<Self.samplesPerSegment {
                dense.append(Self.catmullRom(p0, p1, p2, p3, CGFloat(step) / CGFloat(Self.samplesPerSegment)))
            }
        }
        if let last = anchors.last {
            anchorIndices.append(dense.count)
            dense.append(last)
        }
        var lengths: [CGFloat] = [0]
        for index in dense.indices.dropFirst() {
            lengths.append(lengths[index - 1] + hypot(dense[index].x - dense[index - 1].x, dense[index].y - dense[index - 1].y))
        }
        points = dense
        self.lengths = lengths
        let total = max(lengths.last ?? 0, 0.0001)
        stops = anchorIndices.map { lengths[$0] / total }
        var elapsed = [0.0]
        for index in anchorIndices.indices.dropFirst() {
            let span = Double(lengths[anchorIndices[index]] - lengths[anchorIndices[index - 1]])
            elapsed.append(elapsed[index - 1] + pow(span, 0.7) + Self.dwell * pow(Double(total) / Double(max(anchors.count - 1, 1)), 0.7))
        }
        let duration = max(elapsed.last ?? 1, 0.0001)
        beats = elapsed.map { $0 / duration }
    }

    func fraction(atBeat beat: Double) -> Double {
        let u = min(max(beat, 0), 1)
        guard beats.count > 1, let segment = beats.indices.dropFirst().first(where: { beats[$0] >= u }) else { return u }
        let local = (u - beats[segment - 1]) / max(beats[segment] - beats[segment - 1], 0.0001)
        let eased = Self.cruise * local + (1 - Self.cruise) * Easing.easeInOut(local)
        return Double(stops[segment - 1]) + Double(stops[segment] - stops[segment - 1]) * eased
    }

    var length: CGFloat { lengths.last ?? 0 }

    func point(at fraction: Double) -> CGPoint {
        guard points.count > 1 else { return points.first ?? .zero }
        let target = CGFloat(min(max(fraction, 0), 1)) * length
        var low = 0
        var high = lengths.count - 1
        while high - low > 1 {
            let mid = (low + high) / 2
            if lengths[mid] < target { low = mid } else { high = mid }
        }
        let span = lengths[high] - lengths[low]
        let f = span > 0 ? (target - lengths[low]) / span : 0
        return CGPoint(x: points[low].x + (points[high].x - points[low].x) * f, y: points[low].y + (points[high].y - points[low].y) * f)
    }

    func resampled(count: Int) -> [CGPoint] {
        (0...count).map { point(at: Double($0) / Double(count)) }
    }

    private static func catmullRom(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint, _ p3: CGPoint, _ s: CGFloat) -> CGPoint {
        func knot(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
            max(pow(hypot(b.x - a.x, b.y - a.y), 0.5), 0.0001)
        }
        func mix(_ a: CGPoint, _ b: CGPoint, _ ta: CGFloat, _ tb: CGFloat, _ t: CGFloat) -> CGPoint {
            let f = (t - ta) / (tb - ta)
            return CGPoint(x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f)
        }
        let t0: CGFloat = 0
        let t1 = t0 + knot(p0, p1)
        let t2 = t1 + knot(p1, p2)
        let t3 = t2 + knot(p2, p3)
        let t = t1 + (t2 - t1) * s
        let a1 = mix(p0, p1, t0, t1, t)
        let a2 = mix(p1, p2, t1, t2, t)
        let a3 = mix(p2, p3, t2, t3, t)
        let b1 = mix(a1, a2, t0, t2, t)
        let b2 = mix(a2, a3, t1, t3, t)
        return mix(b1, b2, t1, t2, t)
    }
}
