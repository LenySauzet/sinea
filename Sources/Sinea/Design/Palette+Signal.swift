import SwiftUI

extension Palette {
    nonisolated enum Signal {
        static let accent = Violet.v600
        static let accentHover = Color(light: Color(hex: 0x6A47E6), dark: Color(hex: 0x8460F7))
        static let accentPressed = Violet.v700
        static let accentText = Color(light: Color(hex: 0x6A47E6), dark: Violet.v400, lightContrast: Violet.v800, darkContrast: Violet.v300)
        static let accentWash = Color(light: Violet.v500.opacity(0.12), dark: Violet.v500.opacity(0.2))
        static let focus = Color(light: Violet.v600.opacity(0.5), dark: Violet.v400.opacity(0.6))
        static let success = Color(light: Color(hex: 0x17804D), dark: Color(hex: 0x4CC38A))
        static let warning = Color(light: Color(hex: 0x946000), dark: Color(hex: 0xF2B54A))
        static let critical = Color(light: Color(hex: 0xD23434), dark: Color(hex: 0xFF6B6B))
        static let warningWash = Color(light: Color(hex: 0x946000, opacity: 0.1), dark: Color(hex: 0xF2B54A, opacity: 0.14))
        static let criticalWash = Color(light: Color(hex: 0xD23434, opacity: 0.08), dark: Color(hex: 0xFF6B6B, opacity: 0.14))
    }
}
