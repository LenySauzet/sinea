import AppKit
import SwiftUI

extension MenuItem {
    var image: NSImage? {
        guard let systemImage, let symbol = NSImage(systemSymbolName: systemImage, accessibilityDescription: nil) else { return nil }
        guard let tint else { return symbol }
        let colored = symbol.withSymbolConfiguration(
            NSImage.SymbolConfiguration(paletteColors: [.black.withAlphaComponent(0.85), NSColor(tint)]))
        colored?.isTemplate = false
        return colored
    }
}
