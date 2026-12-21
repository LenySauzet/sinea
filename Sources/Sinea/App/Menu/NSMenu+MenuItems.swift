import AppKit
import SwiftUI

extension NSMenu {
    convenience init(items: [MenuItem]) {
        self.init()
        autoenablesItems = false
        items.forEach { addItem(Self.menuItem(for: $0)) }
    }

    private static func menuItem(for item: MenuItem) -> NSMenuItem {
        let menuItem: NSMenuItem
        switch item.kind {
        case .divider:
            return .separator()
        case .action(let perform):
            menuItem = NSMenuItem(title: item.title, perform: perform)
        case .toggle(let isOn, let perform):
            menuItem = NSMenuItem(title: item.title, perform: perform)
            menuItem.state = isOn ? .on : .off
        case .submenu(let children):
            menuItem = NSMenuItem(title: item.title, action: nil, keyEquivalent: "")
            menuItem.submenu = NSMenu(items: children)
        case .note:
            menuItem = NSMenuItem(title: item.title, action: nil, keyEquivalent: "")
            menuItem.isEnabled = false
        }
        if !item.isEnabled { menuItem.isEnabled = false }
        menuItem.image = item.systemImage.flatMap { NSImage(systemSymbolName: $0, accessibilityDescription: nil) }
        if let shortcut = item.shortcut {
            menuItem.keyEquivalent = shortcut.key == .space ? " " : String(shortcut.key.character)
            menuItem.keyEquivalentModifierMask = NSEvent.ModifierFlags(shortcut.modifiers)
        }
        return menuItem
    }
}

private final class MenuActionTarget: NSObject {
    let perform: () -> Void

    init(_ perform: @escaping () -> Void) {
        self.perform = perform
    }

    @objc func performAction(_ sender: NSMenuItem) {
        perform()
    }
}

private extension NSMenuItem {
    convenience init(title: String, perform: @escaping () -> Void) {
        let target = MenuActionTarget(perform)
        self.init(title: title, action: #selector(MenuActionTarget.performAction(_:)), keyEquivalent: "")
        self.target = target
        representedObject = target
    }
}

private extension NSEvent.ModifierFlags {
    init(_ modifiers: EventModifiers) {
        self = []
        if modifiers.contains(.command) { insert(.command) }
        if modifiers.contains(.option) { insert(.option) }
        if modifiers.contains(.control) { insert(.control) }
        if modifiers.contains(.shift) { insert(.shift) }
    }
}
