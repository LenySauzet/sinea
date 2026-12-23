import AppKit
import SwiftUI

struct MenuButton<Label: View>: View {
    var alignsTrailing = false
    let items: () -> [MenuItem]
    @ViewBuilder let label: Label
    @State private var anchor = MenuAnchor()

    var body: some View {
        Button(action: present) { label }
            .background(MenuAnchorView(anchor: anchor))
    }

    private func present() {
        guard let view = anchor.view else { return }
        let menu = NSMenu(items: items())
        let x = alignsTrailing ? view.bounds.width - menu.size.width : 0
        menu.popUp(positioning: nil, at: NSPoint(x: x, y: view.bounds.height + Space.xs), in: view)
    }
}

private final class MenuAnchor {
    weak var view: NSView?
}

private final class FlippedView: NSView {
    override var isFlipped: Bool { true }
}

private struct MenuAnchorView: NSViewRepresentable {
    let anchor: MenuAnchor

    func makeNSView(context: Context) -> NSView {
        let view = FlippedView()
        anchor.view = view
        return view
    }

    func updateNSView(_ view: NSView, context: Context) {
        anchor.view = view
    }
}
