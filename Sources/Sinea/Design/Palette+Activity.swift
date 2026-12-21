import SwiftUI

extension Palette {
    nonisolated enum Activity {
        static let levels: [Color] = [
            Color(light: .black.opacity(0.05), dark: .white.opacity(0.06)),
            Color(light: .black.opacity(0.14), dark: .white.opacity(0.16)),
            Color(light: .black.opacity(0.28), dark: .white.opacity(0.3)),
            Color(light: .black.opacity(0.5), dark: .white.opacity(0.52)),
            Color(light: .black.opacity(0.8), dark: .white.opacity(0.85)),
        ]
    }
}
