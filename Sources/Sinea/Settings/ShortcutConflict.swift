import AppKit
import Carbon.HIToolbox

enum ShortcutConflict: Equatable {
    case needsModifier
    case typesCharacter
    case taken

    static func find(for shortcut: Shortcut, reserved: [Shortcut]) -> ShortcutConflict? {
        let modifiers = shortcut.modifiers
        let hasCommandOrControl = !modifiers.isDisjoint(with: [.command, .control])
        if !shortcut.isFunctionKey, !hasCommandOrControl, !modifiers.contains(.option) { return .needsModifier }
        if !hasCommandOrControl, shortcut.isCharacterKey { return .typesCharacter }
        if modifiers == .command || (modifiers == [.command, .shift] && shortcut.isCharacterKey) { return .taken }
        if reserved.contains(where: { $0.matches(keyCode: shortcut.keyCode, modifiers: modifiers) }) { return .taken }
        return nil
    }

    static var systemShortcuts: [Shortcut] {
        var unmanaged: Unmanaged<CFArray>?
        guard CopySymbolicHotKeys(&unmanaged) == noErr, let entries = unmanaged?.takeRetainedValue() as? [[String: Any]] else { return [] }
        return entries.compactMap { entry in
            guard
                entry[kHISymbolicHotKeyEnabled as String] as? Bool == true,
                let code = entry[kHISymbolicHotKeyCode as String] as? Int,
                let carbon = entry[kHISymbolicHotKeyModifiers as String] as? Int
            else { return nil }
            return Shortcut(keyCode: UInt16(code), modifiers: NSEvent.ModifierFlags(carbon: carbon))
        }
    }

    func message(for shortcut: Shortcut) -> String {
        switch self {
        case .needsModifier: "A shortcut needs ⌘, ⌥ or ⌃. Choose another shortcut."
        case .typesCharacter: "\(shortcut.title) types a character in your layout. Choose another shortcut."
        case .taken: "\(shortcut.title) is already used by another app or by macOS. Choose another shortcut."
        }
    }
}

private extension NSEvent.ModifierFlags {
    init(carbon: Int) {
        self = []
        if carbon & cmdKey != 0 { insert(.command) }
        if carbon & optionKey != 0 { insert(.option) }
        if carbon & controlKey != 0 { insert(.control) }
        if carbon & shiftKey != 0 { insert(.shift) }
    }
}
