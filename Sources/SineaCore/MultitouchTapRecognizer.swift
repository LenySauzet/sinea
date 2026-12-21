import simd

public struct MultitouchTapRecognizer: Sendable {
    private let maximumDuration: Double
    private let maximumTravel: Float

    private var start: Double?
    private var fingerCount = 0
    private var anchor = Point.zero
    private var travel: Float = 0

    public init(maximumDuration: Double = 0.3, maximumTravel: Float = 0.04) {
        self.maximumDuration = maximumDuration
        self.maximumTravel = maximumTravel
    }

    public mutating func track(fingers: [Point], at time: Double) -> Int? {
        guard !fingers.isEmpty else { return lift(at: time) }
        let centroid = fingers.centroid
        if start == nil { start = time }
        if fingers.count > fingerCount {
            fingerCount = fingers.count
            anchor = centroid
        } else if fingers.count == fingerCount {
            travel = max(travel, simd_distance(anchor, centroid))
        }
        return nil
    }

    private mutating func lift(at time: Double) -> Int? {
        defer {
            start = nil
            fingerCount = 0
            travel = 0
        }
        guard let start, time - start <= maximumDuration, travel <= maximumTravel, fingerCount > 1 else { return nil }
        return fingerCount
    }
}
