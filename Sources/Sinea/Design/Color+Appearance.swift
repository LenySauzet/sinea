import AppKit
import SwiftUI

nonisolated extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }

    init(light: Color, dark: Color, lightContrast: Color? = nil, darkContrast: Color? = nil) {
        let resolved = (
            light: NSColor(light), dark: NSColor(dark),
            lightContrast: NSColor(lightContrast ?? light), darkContrast: NSColor(darkContrast ?? dark)
        )
        self.init(
            nsColor: NSColor(name: nil) { appearance in
                switch appearance.bestMatch(from: [.aqua, .darkAqua, .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua]) {
                case .darkAqua: resolved.dark
                case .accessibilityHighContrastAqua: resolved.lightContrast
                case .accessibilityHighContrastDarkAqua: resolved.darkContrast
                default: resolved.light
                }
            })
    }
}
