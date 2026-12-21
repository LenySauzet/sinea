import AppKit
import SwiftUI

struct InteractionArea: NSViewRepresentable {
    let onClick: () -> Void
    let menu: () -> [MenuItem]

    func makeNSView(context: Context) -> InteractionView {
        InteractionView()
    }

    func updateNSView(_ view: InteractionView, context: Context) {
        view.onClick = onClick
        view.menuItems = menu
    }
}

final class InteractionView: NSView {
    var onClick: (() -> Void)?
    var menuItems: () -> [MenuItem] = { [] }

    override var mouseDownCanMoveWindow: Bool { false }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {}

    override func mouseUp(with event: NSEvent) {
        guard bounds.contains(convert(event.locationInWindow, from: nil)) else { return }
        onClick?()
    }

    override func menu(for event: NSEvent) -> NSMenu? {
        NSMenu(items: menuItems())
    }
}
