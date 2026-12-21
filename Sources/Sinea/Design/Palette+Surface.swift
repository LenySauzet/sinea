import SwiftUI

extension Palette {
    nonisolated enum Surface {
        static let base = Color(light: Color(hex: 0xECEBF2), dark: Color(hex: 0x08080D))
        static let panel = Color(light: Color(hex: 0xFBFBFD), dark: Color(hex: 0x12121B))
        static let canvas = panel
        static let card = Color(light: Color(hex: 0xFFFFFF), dark: Color(hex: 0x181823))
        static let raised = Color(light: Color(hex: 0xF2F1F7), dark: Color(hex: 0x20202D))
        static let pressed = Color(light: Color(hex: 0xE8E7F0), dark: Color(hex: 0x282837))
        static let well = Color(hex: 0x0B0B11)
        static let scrim = Color(light: .black.opacity(0.2), dark: .black.opacity(0.55))
    }
}
