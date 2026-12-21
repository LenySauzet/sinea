import AppKit
import SwiftUI

struct MenuAction {
    let title: String
    var children: [MenuAction] = []
    var action: () -> Void = {}

    fileprivate func item(target: InteractionView) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        if children.isEmpty {
            item.action = #selector(InteractionView.performMenuAction(_:))
            item.target = target
            item.representedObject = ActionBox(action)
        } else {
            let submenu = NSMenu()
            children.forEach { submenu.addItem($0.item(target: target)) }
            item.submenu = submenu
        }
        return item
    }
}

private final class ActionBox {
    let action: () -> Void

    init(_ action: @escaping () -> Void) {
        self.action = action
    }
}

struct InteractionArea: NSViewRepresentable {
    let onClick: () -> Void
    let menu: () -> [MenuAction]

    func makeNSView(context: Context) -> InteractionView {
        InteractionView()
    }

    func updateNSView(_ view: InteractionView, context: Context) {
        view.onClick = onClick
        view.menuActions = menu
    }
}

final class InteractionView: NSView {
    var onClick: (() -> Void)?
    var menuActions: () -> [MenuAction] = { [] }

    override var mouseDownCanMoveWindow: Bool { false }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {}

    override func mouseUp(with event: NSEvent) {
        guard bounds.contains(convert(event.locationInWindow, from: nil)) else { return }
        onClick?()
    }

    override func menu(for event: NSEvent) -> NSMenu? {
        let menu = NSMenu()
        menuActions().forEach { menu.addItem($0.item(target: self)) }
        return menu
    }

    @objc fileprivate func performMenuAction(_ sender: NSMenuItem) {
        (sender.representedObject as? ActionBox)?.action()
    }
}
