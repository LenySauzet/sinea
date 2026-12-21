import SwiftUI

extension Palette {
    nonisolated enum Line {
        static let hairline = Color(
            light: .black.opacity(0.08), dark: .white.opacity(0.09), lightContrast: .black.opacity(0.3), darkContrast: .white.opacity(0.3))
        static let separator = Color(
            light: .black.opacity(0.1), dark: .white.opacity(0.1), lightContrast: .black.opacity(0.35), darkContrast: .white.opacity(0.35))
        static let control = Color(
            light: .black.opacity(0.16), dark: .white.opacity(0.16), lightContrast: .black.opacity(0.5), darkContrast: .white.opacity(0.5))
    }
}
