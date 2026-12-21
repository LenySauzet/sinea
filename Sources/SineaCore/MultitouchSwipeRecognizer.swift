public struct MultitouchSwipeRecognizer: Sendable {
    public enum Direction: Sendable {
        case up
        case down
    }

    private static let maximumSlant: Float = 0.6

    public let fingerCount: Int
    private let direction: Direction
    private let minimumTravel: Float
    private let maximumDuration: Double

    private var anchor: Point?
    private var start = 0.0
    private var isSettled = false

    public init(fingerCount: Int = 3, direction: Direction = .down, minimumTravel: Float = 0.12, maximumDuration: Double = 0.7) {
        self.fingerCount = fingerCount
        self.direction = direction
        self.minimumTravel = minimumTravel
        self.maximumDuration = maximumDuration
    }

    public mutating func track(fingers: [Point], at time: Double) -> Bool {
        if fingers.isEmpty {
            anchor = nil
            isSettled = false
            return false
        }
        if fingers.count > fingerCount { isSettled = true }
        guard fingers.count == fingerCount, !isSettled else {
            anchor = nil
            return false
        }
        let centroid = fingers.centroid
        guard let anchor else {
            self.anchor = centroid
            start = time
            return false
        }
        let delta = centroid - anchor
        let travel = direction == .down ? -delta.y : delta.y
        guard time - start <= maximumDuration else {
            isSettled = true
            return false
        }
        guard travel >= minimumTravel, abs(delta.x) < travel * Self.maximumSlant else { return false }
        isSettled = true
        return true
    }
}
