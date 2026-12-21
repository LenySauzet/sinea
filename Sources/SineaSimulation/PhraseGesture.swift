import SineaCore
import simd

public enum PhraseStyle: String, Sendable {
    case wordByWord
    case continuous
    case clutched
}

public enum PhraseGesture {
    private static let clutchReach: ClosedRange<Float> = 5...9
    private static let shortestTransition: Float = 0.05
    private static let transitionBow: Float = 0.12

    public static func strokes(for words: [[Point]], style: PhraseStyle, using generator: inout SeededGenerator) -> [[Point]] {
        switch style {
        case .wordByWord:
            words
        case .continuous:
            [joined(words, using: &generator)]
        case .clutched:
            clutched(joined(words, using: &generator), using: &generator)
        }
    }

    private static func joined(_ words: [[Point]], using generator: inout SeededGenerator) -> [Point] {
        var line: [Point] = []
        for word in words where !word.isEmpty {
            if let end = line.last, let start = word.first {
                line += transition(from: end, to: start, using: &generator)
            }
            line += word
        }
        return SyntheticTrace.smoothed(line, radius: 2)
    }

    private static func transition(from start: Point, to end: Point, using generator: inout SeededGenerator) -> [Point] {
        let distance = simd_distance(start, end)
        guard distance > shortestTransition else { return [] }
        let direction = (end - start) / distance
        let normal = Point(-direction.y, direction.x)
        let control = (start + end) / 2 + normal * distance * transitionBow * generator.gaussian()
        let count = max(2, Int(distance / SyntheticTrace.step))
        return (1..<count).map { index in
            let t = Point(repeating: Float(index) / Float(count))
            return simd_mix(simd_mix(start, control, t), simd_mix(control, end, t), t)
        }
    }

    private static func clutched(_ line: [Point], using generator: inout SeededGenerator) -> [[Point]] {
        var strokes: [[Point]] = []
        var current: [Point] = []
        var travelled: Float = 0
        var reach = Float.random(in: clutchReach, using: &generator)
        for point in line {
            if let previous = current.last { travelled += simd_distance(previous, point) }
            current.append(point)
            if travelled >= reach {
                strokes.append(current)
                current = [point]
                travelled = 0
                reach = Float.random(in: clutchReach, using: &generator)
            }
        }
        if current.count > 1 { strokes.append(current) }
        return strokes
    }
}
