import AppKit
import Carbon.HIToolbox
import SwiftUI

nonisolated struct Shortcut: Codable, Hashable, Sendable {
    private static let namedKeys: [Int: (name: String, equivalent: KeyEquivalent?)] = [
        kVK_Space: ("Space", .space),
        kVK_Return: ("return", .return),
        kVK_Tab: ("tab", .tab),
        kVK_Delete: ("delete", .delete),
        kVK_ForwardDelete: ("⌦", .deleteForward),
        kVK_Escape: ("esc", .escape),
        kVK_LeftArrow: ("←", .leftArrow),
        kVK_RightArrow: ("→", .rightArrow),
        kVK_UpArrow: ("↑", .upArrow),
        kVK_DownArrow: ("↓", .downArrow),
        kVK_Home: ("↖", .home),
        kVK_End: ("↘", .end),
        kVK_PageUp: ("⇞", .pageUp),
        kVK_PageDown: ("⇟", .pageDown),
        kVK_F1: ("F1", nil), kVK_F2: ("F2", nil), kVK_F3: ("F3", nil), kVK_F4: ("F4", nil),
        kVK_F5: ("F5", nil), kVK_F6: ("F6", nil), kVK_F7: ("F7", nil), kVK_F8: ("F8", nil),
        kVK_F9: ("F9", nil), kVK_F10: ("F10", nil), kVK_F11: ("F11", nil), kVK_F12: ("F12", nil),
        kVK_F13: ("F13", nil), kVK_F14: ("F14", nil), kVK_F15: ("F15", nil), kVK_F16: ("F16", nil),
        kVK_F17: ("F17", nil), kVK_F18: ("F18", nil), kVK_F19: ("F19", nil),
    ]
    private static let functionKeys: Set<Int> = [
        kVK_F1, kVK_F2, kVK_F3, kVK_F4, kVK_F5, kVK_F6, kVK_F7, kVK_F8, kVK_F9, kVK_F10, kVK_F11, kVK_F12, kVK_F13, kVK_F14, kVK_F15,
        kVK_F16, kVK_F17, kVK_F18, kVK_F19,
    ]
    private static let glyphs: [(NSEvent.ModifierFlags, String)] = [(.control, "⌃"), (.option, "⌥"), (.shift, "⇧"), (.command, "⌘")]
    static let relevantModifiers: NSEvent.ModifierFlags = [.control, .option, .shift, .command]
    static let optionSpace = Shortcut(keyCode: UInt16(kVK_Space), modifiers: [.option])

    let keyCode: UInt16
    private let modifierBits: UInt
    private let character: String

    init(keyCode: UInt16, modifiers: NSEvent.ModifierFlags, character: String = "") {
        self.keyCode = keyCode
        modifierBits = modifiers.intersection(Self.relevantModifiers).rawValue
        self.character = Self.namedKeys[Int(keyCode)] == nil ? character.uppercased() : ""
    }

    init?(legacy name: String) {
        let space = UInt16(kVK_Space)
        switch name {
        case "optionSpace": self.init(keyCode: space, modifiers: [.option])
        case "controlOptionSpace": self.init(keyCode: space, modifiers: [.control, .option])
        case "shiftCommandSpace": self.init(keyCode: space, modifiers: [.shift, .command])
        default: return nil
        }
    }

    var modifiers: NSEvent.ModifierFlags {
        NSEvent.ModifierFlags(rawValue: modifierBits)
    }

    var isCharacterKey: Bool {
        Self.namedKeys[Int(keyCode)] == nil
    }

    var isFunctionKey: Bool {
        Self.functionKeys.contains(Int(keyCode))
    }

    var keyName: String {
        Self.namedKeys[Int(keyCode)]?.name ?? character
    }

    var keys: [String] {
        Self.glyphs(of: modifiers) + [keyName]
    }

    var title: String {
        Self.glyphs(of: modifiers).joined() + " " + keyName
    }

    static func glyphs(of modifiers: NSEvent.ModifierFlags) -> [String] {
        glyphs.filter { modifiers.contains($0.0) }.map(\.1)
    }

    var spokenTitle: String {
        let names: [(NSEvent.ModifierFlags, String)] = [
            (.control, "Control"), (.option, "Option"), (.shift, "Shift"), (.command, "Command"),
        ]
        return (names.filter { modifiers.contains($0.0) }.map(\.1) + [keyName]).joined(separator: " ")
    }

    var carbonModifiers: UInt32 {
        var result = 0
        if modifiers.contains(.command) { result |= cmdKey }
        if modifiers.contains(.option) { result |= optionKey }
        if modifiers.contains(.control) { result |= controlKey }
        if modifiers.contains(.shift) { result |= shiftKey }
        return UInt32(result)
    }

    var keyboardShortcut: KeyboardShortcut? {
        let equivalent: KeyEquivalent
        if let named = Self.namedKeys[Int(keyCode)] {
            guard let named = named.equivalent else { return nil }
            equivalent = named
        } else if let first = character.lowercased().first {
            equivalent = KeyEquivalent(first)
        } else {
            return nil
        }
        var eventModifiers: SwiftUI.EventModifiers = []
        if modifiers.contains(.command) { eventModifiers.insert(.command) }
        if modifiers.contains(.option) { eventModifiers.insert(.option) }
        if modifiers.contains(.control) { eventModifiers.insert(.control) }
        if modifiers.contains(.shift) { eventModifiers.insert(.shift) }
        return KeyboardShortcut(equivalent, modifiers: eventModifiers)
    }

    func matches(keyCode: UInt16, modifiers: NSEvent.ModifierFlags) -> Bool {
        self.keyCode == keyCode && self.modifiers == modifiers.intersection(Self.relevantModifiers)
    }
}
