import SwiftUI

nonisolated enum Mood: String, CaseIterable, Sendable {
    case dusk
    case dawn
    case tide
    case ember
    case ink

    var mesh: [UInt32] {
        switch self {
        case .dusk:
            [0x08080F, 0x0D0B1E, 0x161036, 0x0A0918, 0x1E1550, 0x3A2496, 0x0C0B1C, 0x241A66, 0x5B3FD0, 0x0A0A16, 0x161040, 0x2B2380]
        case .dawn:
            [0x0A0912, 0x150E24, 0x2A1430, 0x0C0A18, 0x2A1A5A, 0x6A3A8C, 0x0D0B1C, 0x3A2290, 0xC0709A, 0x0B0A16, 0x1E1650, 0x5A3AA0]
        case .tide:
            [0x07090F, 0x0A1020, 0x0E1A36, 0x080B16, 0x142060, 0x1F3FA8, 0x0A0D1C, 0x1D2A80, 0x3E7BD8, 0x090A14, 0x14185A, 0x2A2F9A]
        case .ember:
            [0x0A0910, 0x120C1A, 0x241024, 0x0C0A16, 0x2A1450, 0x5A2A7A, 0x0D0A1A, 0x3B1E80, 0x9A4AB0, 0x0A0914, 0x1C1248, 0x3A1F7A]
        case .ink:
            [0x08080D, 0x0B0B14, 0x10101E, 0x09090F, 0x16133A, 0x261C66, 0x0A0A12, 0x1A154A, 0x3A2A9A, 0x09090F, 0x101028, 0x1A1650]
        }
    }

    var ribbon: [UInt32] {
        switch self {
        case .dusk, .ink: [0x2E33FF, 0x8C66FA, 0x8CD6FF]
        case .dawn: [0x5B4BFF, 0xB78CFF, 0xFFC2D6]
        case .tide: [0x2E33FF, 0x6F8BFF, 0x8CD6FF]
        case .ember: [0x4A3BFF, 0xA96BFF, 0xFF9EC8]
        }
    }

    var glow: UInt32 {
        switch self {
        case .dusk: 0x8C66FA
        case .dawn: 0xE59ACB
        case .tide: 0x6FB8FF
        case .ember: 0xC27BFF
        case .ink: 0x7357F6
        }
    }

    var seed: UInt64 {
        switch self {
        case .dusk: 7
        case .dawn: 21
        case .tide: 42
        case .ember: 99
        case .ink: 3
        }
    }

    var sweep: Double {
        switch self {
        case .dusk: 0.55
        case .dawn: 0.45
        case .tide: 0.62
        case .ember: 0.5
        case .ink: 0.7
        }
    }

    var lift: Double {
        switch self {
        case .dusk, .ink: 0
        case .dawn: 0.1
        case .tide: -0.08
        case .ember: 0.05
        }
    }

    var ground: Color {
        Color(hex: mesh[4])
    }
}
