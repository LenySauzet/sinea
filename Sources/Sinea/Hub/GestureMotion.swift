import CoreGraphics

nonisolated enum GestureMotion: Equatable, Sendable {
    enum Direction: Equatable, Sendable {
        case up
        case down
        case left
        case right

        var delta: CGVector {
            switch self {
            case .up: CGVector(dx: 0, dy: -26)
            case .down: CGVector(dx: 0, dy: 26)
            case .left: CGVector(dx: -34, dy: 0)
            case .right: CGVector(dx: 34, dy: 0)
            }
        }
    }

    case swipe(fingers: Int, Direction)
    case tap(fingers: Int)
    case click(fingers: Int)
    case trace
    case sentence
    case restThenMove
    case pill
    case keys([String])
    case doubleClickWord

    static func progress(after elapsed: Double, loop: Double, rest: Double) -> Double {
        let time = elapsed.truncatingRemainder(dividingBy: loop + rest)
        guard time < loop else { return 1 }
        let linear = max(time, 0) / loop
        return linear < 0.5 ? 2 * linear * linear : 1 - pow(-2 * linear + 2, 2) / 2
    }
}
