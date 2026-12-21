import SwiftUI

extension Palette {
    nonisolated enum Ink {
        static let primary = Color(light: .black.opacity(0.88), dark: .white.opacity(0.92), lightContrast: .black, darkContrast: .white)
        static let secondary = Color(
            light: .black.opacity(0.58), dark: .white.opacity(0.62), lightContrast: .black.opacity(0.76), darkContrast: .white.opacity(0.8))
        static let tertiary = Color(
            light: .black.opacity(0.44), dark: .white.opacity(0.42), lightContrast: .black.opacity(0.62), darkContrast: .white.opacity(0.62)
        )
        static let disabled = Color(light: .black.opacity(0.25), dark: .white.opacity(0.26))
        static let onAccent = Color.white
        static let onWell = Color.white.opacity(0.92)
        static let onWellSecondary = Color.white.opacity(0.5)
    }
}
