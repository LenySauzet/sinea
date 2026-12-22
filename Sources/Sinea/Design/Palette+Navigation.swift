import SwiftUI

extension Palette {
    nonisolated enum Navigation {
        static let hover = Color(light: Color(hex: 0xE2E1EA), dark: Color(hex: 0x13131B))
        static let panelHover = Color(light: .black.opacity(0.05), dark: .white.opacity(0.055))
        static let pressed = Color(light: Color(hex: 0xD8D7E2), dark: Color(hex: 0x1A1A24))
        static let selection = Color(light: Color(hex: 0xFFFFFF), dark: Color(hex: 0x222230))
        static let selectionPressed = Color(light: Color(hex: 0xF4F3F8), dark: Color(hex: 0x2A2A3A))
        static let selectionEdge = Color(light: .black.opacity(0.06), dark: .white.opacity(0.07))
        static let selectionShadow = Color(light: .black.opacity(0.07), dark: .black.opacity(0.5))
    }
}
