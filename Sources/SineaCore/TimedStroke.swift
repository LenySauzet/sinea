public struct TimedStroke: Sendable, Codable, Equatable {
    public let points: [Point]
    public let times: [Float]

    public init(points: [Point], times: [Float]) {
        self.points = points
        self.times = times
    }
}
