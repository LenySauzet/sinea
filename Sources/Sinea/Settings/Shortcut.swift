import AppKit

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

    var modifiers: NSEvent.ModifierFlags {
        switch self {
        case .optionSpace: [.option]
        case .controlOptionSpace: [.control, .option]
        case .shiftCommandSpace: [.shift, .command]
        }
    }
}
