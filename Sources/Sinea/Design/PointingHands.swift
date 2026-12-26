import CoreGraphics
import Foundation

final class PointingHands {
    private var frames: [UUID: CGRect] = [:]

    var all: [CGRect] {
        Array(frames.values)
    }

    func place(_ id: UUID, at frame: CGRect?) {
        frames[id] = frame.flatMap { $0.isEmpty ? nil : $0 }
    }

    func contains(_ point: CGPoint) -> Bool {
        frames.values.contains { $0.contains(point) }
    }
}
