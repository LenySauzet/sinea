import simd

public typealias Point = SIMD2<Float>

public enum Polyline {
    public static func length(of points: [Point]) -> Float {
        guard points.count > 1 else { return 0 }
        var total: Float = 0
        for index in 1..<points.count {
            total += simd_distance(points[index - 1], points[index])
        }
        return total
    }

    public static func normalized(_ points: [Point]) -> [Point] {
        guard let first = points.first else { return [] }
        let lower = points.reduce(first) { simd_min($0, $1) }
        let upper = points.reduce(first) { simd_max($0, $1) }
        let size = max(upper.x - lower.x, upper.y - lower.y)
        guard size > 0 else { return points.map { _ in .zero } }
        let center = (lower + upper) / 2
        return points.map { ($0 - center) / size }
    }

    public static func resample(_ points: [Point], count: Int) -> [Point] {
        guard let first = points.first, let last = points.last else { return [] }
        let spacing = length(of: points) / Float(count - 1)
        guard spacing > 0 else { return Array(repeating: first, count: count) }

        var result = [first]
        result.reserveCapacity(count)
        var position = first
        var travelled: Float = 0
        var index = 1
        while index < points.count, result.count < count - 1 {
            let target = points[index]
            let segment = simd_distance(position, target)
            if segment > 0, travelled + segment >= spacing {
                position = simd_mix(position, target, Point(repeating: (spacing - travelled) / segment))
                result.append(position)
                travelled = 0
            } else {
                travelled += segment
                position = target
                index += 1
            }
        }
        while result.count < count {
            result.append(last)
        }
        return result
    }
}

extension Collection<Point> {
    var centroid: Point {
        reduce(.zero, +) / Float(count)
    }
}
