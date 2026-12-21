import simd

public struct RestingHoldRecognizer: Sendable {
    public enum Event: Sendable, Equatable {
        case began
        case moved(Point)
        case ended
    }

    private let fingerCount: Int
    private let holdDuration: Double
    private let tolerance: Float

    private var start: Double?
    private var anchor = Point.zero
    private var isDisqualified = false
    private var isActive = false
    private var last = Point.zero
    private var lastCount = 0

    public init(fingerCount: Int = 2, holdDuration: Double = 0.36, tolerance: Float = 0.012) {
        self.fingerCount = fingerCount
        self.holdDuration = holdDuration
        self.tolerance = tolerance
    }

    public mutating func track(fingers: [Point], at time: Double) -> Event? {
        guard !fingers.isEmpty else {
            defer { reset() }
            return isActive ? .ended : nil
        }
        let centroid = fingers.centroid
        if isActive {
            defer {
                last = centroid
                lastCount = fingers.count
            }
            return fingers.count == lastCount ? .moved(centroid - last) : nil
        }
        guard !isDisqualified else { return nil }
        guard fingers.count == fingerCount else {
            if fingers.count > fingerCount { isDisqualified = true }
            start = nil
            return nil
        }
        guard let start else {
            self.start = time
            anchor = centroid
            return nil
        }
        guard simd_distance(centroid, anchor) <= tolerance else {
            isDisqualified = true
            return nil
        }
        guard time - start >= holdDuration else { return nil }
        isActive = true
        last = centroid
        lastCount = fingers.count
        return .began
    }

    private mutating func reset() {
        start = nil
        isDisqualified = false
        isActive = false
        lastCount = 0
    }
}
