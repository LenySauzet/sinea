import SineaCore
import simd

enum TraceResampler {
    static let spacing: Float = 0.1
    private static let tolerance: Float = 1e-6

    static func resample(_ points: [Point], spacing: Float = spacing) -> [Point] {
        guard let first = points.first else { return [] }
        var distances: [Float] = [0]
        distances.reserveCapacity(points.count)
        for index in points.indices.dropFirst() {
            distances.append(distances[index - 1] + simd_distance(points[index - 1], points[index]))
        }
        let total = distances[distances.count - 1]
        guard total >= spacing else { return [first] }
        var resampled: [Point] = []
        resampled.reserveCapacity(Int(total / spacing) + 1)
        var segment = 0
        var target: Float = 0
        while target <= total + tolerance {
            while segment < points.count - 2, distances[segment + 1] < target { segment += 1 }
            let span = distances[segment + 1] - distances[segment]
            let fraction = span > 0 ? min(max((target - distances[segment]) / span, 0), 1) : 0
            resampled.append(points[segment] + (points[segment + 1] - points[segment]) * fraction)
            target += spacing
        }
        return resampled
    }
}
