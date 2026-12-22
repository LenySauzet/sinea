import CoreGraphics
import Foundation

nonisolated enum SilkLayer: Int, CaseIterable, Sendable {
    case void
    case back
    case front
    case glow

    var resolution: CGFloat {
        switch self {
        case .void, .glow: 0.5
        case .back, .front: 1
        }
    }

    func shift(for depth: Double) -> CGSize {
        let centred = depth - 3
        let settle = min(depth, 1)
        return switch self {
        case .void: .zero
        case .back: CGSize(width: -3 * centred, height: 52 * settle)
        case .front: CGSize(width: -6 * centred, height: 62 * settle)
        case .glow: CGSize(width: -6 * centred, height: 62 * settle)
        }
    }
}
