import AppKit

final class RigidScrollEdgesView: NSView {
    static func lockEdges(around event: NSEvent) {
        guard event.type == .scrollWheel, let window = event.window as? PointerWindow else { return }
        lockEdges(in: window, at: event.locationInWindow)
    }

    static func lockEdges(in window: NSWindow, at location: NSPoint) {
        guard let content = window.contentView else { return }
        var view = content.hitTest(content.convert(location, from: nil))
        while let current = view {
            if let scrollView = current as? NSScrollView { lock(scrollView) }
            view = current.superview
        }
    }

    private static func lock(_ scrollView: NSScrollView) {
        if scrollView.verticalScrollElasticity != .none { scrollView.verticalScrollElasticity = .none }
        if scrollView.horizontalScrollElasticity != .none { scrollView.horizontalScrollElasticity = .none }
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        lockEnclosingScrollView()
    }

    override func layout() {
        super.layout()
        lockEnclosingScrollView()
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }

    private func lockEnclosingScrollView() {
        enclosingScrollView.map(Self.lock)
    }
}
