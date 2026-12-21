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

    func drift(at time: Double) -> CGSize {
        let (amplitude, period, phase): (CGSize, Double, Double) =
            switch self {
            case .void: (.zero, 1, 0)
            case .back: (CGSize(width: 5, height: 3), 26, 0.1)
            case .front: (CGSize(width: 8, height: 4), 19, 0.55)
            case .glow: (CGSize(width: 6, height: 3), 22, 0.3)
            }
        let angle = 2 * Double.pi * (time / period + phase)
        return CGSize(width: amplitude.width * sin(angle), height: amplitude.height * cos(angle * 0.8))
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

    func brightness(at time: Double) -> Double {
        guard self == .glow else { return 1 }
        return 0.86 + 0.14 * sin(2 * Double.pi * time / 9)
    }
}
