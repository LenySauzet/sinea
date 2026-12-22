import CoreGraphics
import Foundation

nonisolated enum SilkLayer: Int, CaseIterable, Sendable {
    case void
    case back
    case front
    case glow

    struct Drift {
        let amplitude: CGSize
        let period: Double
        let phase: Double
    }

    var resolution: CGFloat {
        switch self {
        case .void, .glow: 0.5
        case .back, .front: 1
        }
    }

    var drift: Drift? {
        switch self {
        case .void: nil
        case .back: Drift(amplitude: CGSize(width: 5, height: 3), period: 26, phase: 0.1)
        case .front: Drift(amplitude: CGSize(width: 8, height: 4), period: 19, phase: 0.55)
        case .glow: Drift(amplitude: CGSize(width: 6, height: 3), period: 22, phase: 0.3)
        }
    }

    var breathes: Bool {
        self == .glow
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
