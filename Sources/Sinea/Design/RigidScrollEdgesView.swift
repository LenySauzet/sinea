import AppKit

final class RigidScrollEdgesView: NSView {
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        lockEdges()
    }

    override func layout() {
        super.layout()
        lockEdges()
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }

    private func lockEdges() {
        guard let scrollView = enclosingScrollView else { return }
        scrollView.verticalScrollElasticity = .none
        scrollView.horizontalScrollElasticity = .none
    }
}
