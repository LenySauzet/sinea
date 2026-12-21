import AppKit
import SwiftUI

enum Shortcut: String, CaseIterable, Identifiable {
    case optionSpace
    case controlOptionSpace
    case shiftCommandSpace

    var id: Self { self }

    var title: String {
        switch self {
        case .optionSpace: "⌥ Space"
        case .controlOptionSpace: "⌃⌥ Space"
        case .shiftCommandSpace: "⇧⌘ Space"
        }
    }

    var keys: [String] {
        switch self {
        case .optionSpace: ["⌥", "Space"]
        case .controlOptionSpace: ["⌃", "⌥", "Space"]
        case .shiftCommandSpace: ["⇧", "⌘", "Space"]
        }
    }

    var modifiers: NSEvent.ModifierFlags {
        switch self {
        case .optionSpace: [.option]
        case .controlOptionSpace: [.control, .option]
        case .shiftCommandSpace: [.shift, .command]
        }
    }

    var keyboardShortcut: KeyboardShortcut {
        var eventModifiers: EventModifiers = []
        if modifiers.contains(.command) { eventModifiers.insert(.command) }
        if modifiers.contains(.option) { eventModifiers.insert(.option) }
        if modifiers.contains(.control) { eventModifiers.insert(.control) }
        if modifiers.contains(.shift) { eventModifiers.insert(.shift) }
        return KeyboardShortcut(.space, modifiers: eventModifiers)
    }
}
