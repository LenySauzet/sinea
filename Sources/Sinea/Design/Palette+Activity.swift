import SwiftUI

extension Palette {
    nonisolated enum Activity {
        static let levels: [Color] = [
            Color(light: .black.opacity(0.05), dark: .white.opacity(0.05)),
            Signal.accent.opacity(0.32),
            Signal.accent.opacity(0.45),
            Signal.accent.opacity(0.7),
            Signal.accent,
        ]
    }
}
