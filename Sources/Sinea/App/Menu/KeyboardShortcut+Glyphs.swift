import SwiftUI

extension KeyboardShortcut {
    var glyphs: String {
        let modifiers: [(EventModifiers, String)] = [(.control, "⌃"), (.option, "⌥"), (.shift, "⇧"), (.command, "⌘")]
        let key = key == .space ? " Space" : String(key.character).uppercased()
        return modifiers.filter { self.modifiers.contains($0.0) }.map(\.1).joined() + key
    }
}
