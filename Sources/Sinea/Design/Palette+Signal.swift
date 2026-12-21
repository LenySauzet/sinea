import SwiftUI

extension Palette {
    nonisolated enum Signal {
        static let accent = Violet.v600
        static let accentHover = Violet.v500
        static let accentPressed = Violet.v700
        static let accentText = Color(light: Violet.v800, dark: Violet.v300, lightContrast: Violet.v900, darkContrast: Color(hex: 0xD4CAFF))
        static let accentWash = Color(light: Violet.v600.opacity(0.1), dark: Violet.v600.opacity(0.16))
        static let focus = Violet.v600.opacity(0.3)
        static let success = Color(
            light: Color(hex: 0x137A48), dark: Color(hex: 0x5FD39A), lightContrast: Color(hex: 0x0B5C35), darkContrast: Color(hex: 0x8AE6B8)
        )
        static let warning = Color(
            light: Color(hex: 0x8A5A00), dark: Color(hex: 0xF4BE5C), lightContrast: Color(hex: 0x664200), darkContrast: Color(hex: 0xFFD68A)
        )
        static let critical = Color(
            light: Color(hex: 0xC42B2B), dark: Color(hex: 0xFF7A7A), lightContrast: Color(hex: 0x951E1E), darkContrast: Color(hex: 0xFFA3A3)
        )
    }
}
