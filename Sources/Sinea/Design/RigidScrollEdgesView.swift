import AppKit

final class RigidScrollEdgesView: NSView {
    private static let scrollViews = NSHashTable<NSScrollView>.weakObjects()

    static func lockEdges(before event: NSEvent) {
        guard event.type == .scrollWheel, event.phase == .began || event.phase == .mayBegin else { return }
        scrollViews.allObjects.forEach(lock)
    }

    private static func lock(_ scrollView: NSScrollView) {
        if scrollView.verticalScrollElasticity != .none { scrollView.verticalScrollElasticity = .none }
        if scrollView.horizontalScrollElasticity != .none { scrollView.horizontalScrollElasticity = .none }
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        register()
    }

    override func layout() {
        super.layout()
        register()
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }

    private func register() {
        guard let scrollView = enclosingScrollView else { return }
        Self.scrollViews.add(scrollView)
        Self.lock(scrollView)
    }
}
