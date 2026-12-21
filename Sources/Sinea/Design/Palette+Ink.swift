import SwiftUI

extension Palette {
    nonisolated enum Ink {
        static let primary = Color(
            light: Color(hex: 0x17161F), dark: Color(hex: 0xF3F2F8), lightContrast: Color(hex: 0x000000), darkContrast: Color(hex: 0xFFFFFF)
        )
        static let secondary = Color(
            light: Color(hex: 0x55536A), dark: Color(hex: 0xAAA8BC), lightContrast: Color(hex: 0x33313F), darkContrast: Color(hex: 0xD2D0E0)
        )
        static let tertiary = Color(
            light: Color(hex: 0x6A687E), dark: Color(hex: 0x8A88A0), lightContrast: Color(hex: 0x45435A), darkContrast: Color(hex: 0xB4B2C8)
        )
        static let disabled = Color(light: Color(hex: 0xB4B3C2), dark: Color(hex: 0x4A4960))
        static let onAccent = Color.white
        static let onArt = Color(hex: 0x111118)
        static let onWell = Color(hex: 0xF3F2F8)
        static let onWellSecondary = Color(hex: 0xAAA8BC)
    }
}
