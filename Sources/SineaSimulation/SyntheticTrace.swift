import SineaCore

public enum SyntheticTrace {
    static let step: Float = 0.1

    public static func ideal(for word: String, on layout: KeyboardLayout) -> [Point] {
        layout.trace(for: word)
    }

    public static func sloppy(for word: String, on layout: KeyboardLayout, noise: Float, using generator: inout SeededGenerator) -> [Point]
    {
        let keys = keyCenters(of: word, on: layout).map {
            $0 + Point(generator.gaussian() * noise, generator.gaussian() * noise * 0.8)
        }
        return smoothed(densified(keys), radius: 3)
    }

    public static func hurried(for word: String, on layout: KeyboardLayout, using generator: inout SeededGenerator) -> [Point] {
        let keys = keyCenters(of: word, on: layout)
        guard !keys.isEmpty else { return [] }
        let center = keys.reduce(Point.zero, +) / Float(keys.count)
        let shrunk = keys.map { center + ($0 - center) * 0.88 + Point(generator.gaussian() * 0.2, generator.gaussian() * 0.16) }
        return smoothed(densified(shrunk), radius: 6)
    }

    static func smoothed(_ points: [Point], radius: Int) -> [Point] {
        points.indices.map { index in
            let window = points[max(0, index - radius)...min(points.count - 1, index + radius)]
            return window.reduce(Point.zero, +) / Float(window.count)
        }
    }

    private static func keyCenters(of word: String, on layout: KeyboardLayout) -> [Point] {
        word.gesturePath.compactMap { layout.key(for: $0)?.center }
    }

    private static func densified(_ keys: [Point]) -> [Point] {
        let count = max(2, Int((Polyline.length(of: keys) / step).rounded()))
        return Polyline.resample(keys, count: count)
    }
}
