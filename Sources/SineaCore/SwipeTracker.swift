public struct SwipeTracker: Sendable {
    public enum Event: Sendable, Equatable {
        case up
        case down
        case left
        case right
    }

    private enum Axis {
        case vertical
        case horizontal
    }

    private let verticalThreshold: Double
    private let horizontalThreshold: Double
    private let axisLock: Double

    private var travel = SIMD2<Double>.zero
    private var axis: Axis?
    private var hasFired = false

    public init(verticalThreshold: Double = 46, horizontalThreshold: Double = 40, axisLock: Double = 10) {
        self.verticalThreshold = verticalThreshold
        self.horizontalThreshold = horizontalThreshold
        self.axisLock = axisLock
    }

    public mutating func begin() {
        travel = .zero
        axis = nil
        hasFired = false
    }

    public mutating func track(rightward: Double, upward: Double) -> Event? {
        travel += SIMD2(rightward, upward)
        if axis == nil, max(abs(travel.x), abs(travel.y)) >= axisLock {
            axis = abs(travel.x) > abs(travel.y) ? .horizontal : .vertical
        }
        guard !hasFired, let axis else { return nil }
        switch axis {
        case .vertical:
            guard abs(travel.y) >= verticalThreshold else { return nil }
            hasFired = true
            return travel.y > 0 ? .up : .down
        case .horizontal:
            guard abs(travel.x) >= horizontalThreshold else { return nil }
            hasFired = true
            return travel.x > 0 ? .right : .left
        }
    }
}
