import SwiftUI

extension Palette {
    nonisolated enum Line {
        static let hairline = Color(
            light: .black.opacity(0.07), dark: .white.opacity(0.07), lightContrast: .black.opacity(0.3), darkContrast: .white.opacity(0.3))
        static let separator = Color(
            light: .black.opacity(0.11), dark: .white.opacity(0.11), lightContrast: .black.opacity(0.35), darkContrast: .white.opacity(0.35)
        )
        static let control = separator
    }
}
