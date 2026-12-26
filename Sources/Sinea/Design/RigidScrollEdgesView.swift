import AppKit

final class RigidScrollEdgesView: NSView {
    private static let tolerance: CGFloat = 1
    private static let scrolled = NSHashTable<NSScrollView>.weakObjects()
    private static let held = NSHashTable<NSClipView>.weakObjects()

    static func trackScrolling(after event: NSEvent) {
        guard event.type == .scrollWheel, event.phase == .mayBegin || event.phase == .began,
            let window = event.window as? PointerWindow
        else { return }
        track(in: window, at: event.locationInWindow)
    }

    static func pushesPastEdge(_ event: NSEvent) -> Bool {
        guard event.type == .scrollWheel, event.phase == .changed || event.momentumPhase == .changed,
            event.window is PointerWindow
        else { return false }
        return scrolled.allObjects.contains { isPinned($0, against: event.scrollingDeltaY) }
    }

    private static func isPinned(_ scrollView: NSScrollView, against deltaY: CGFloat) -> Bool {
        guard deltaY != 0, let document = scrollView.documentView else { return false }
        let clip = scrollView.contentView
        let top = -clip.contentInsets.top
        let bottom = document.frame.height - clip.bounds.height + clip.contentInsets.bottom
        guard bottom > top else { return false }
        let y = clip.bounds.origin.y
        return deltaY > 0 ? y <= top + tolerance : y >= bottom - tolerance
    }

    static func track(in window: NSWindow, at location: NSPoint) {
        scrolled.removeAllObjects()
        guard let content = window.contentView else { return }
        var view = content.hitTest(content.convert(location, from: nil))
        while let current = view {
            if let scrollView = current as? NSScrollView {
                hold(scrollView)
                scrolled.add(scrollView)
            }
            view = current.superview
        }
    }

    private static func holdInside(_ scrollView: NSScrollView) {
        let clip = scrollView.contentView
        let origin = clip.bounds.origin
        let inside = clamped(
            origin, bounds: clip.bounds.size, document: scrollView.documentView?.frame.size ?? .zero, insets: clip.contentInsets)
        guard abs(inside.y - origin.y) > tolerance || abs(inside.x - origin.x) > tolerance else { return }
        clip.scroll(to: inside)
        scrollView.reflectScrolledClipView(clip)
    }

    static func clamped(_ origin: NSPoint, bounds: NSSize, document: NSSize, insets: NSEdgeInsets) -> NSPoint {
        let top = -insets.top
        let bottom = max(document.height - bounds.height + insets.bottom, top)
        let leading = -insets.left
        let trailing = max(document.width - bounds.width + insets.right, leading)
        return NSPoint(x: min(max(origin.x, leading), trailing), y: min(max(origin.y, top), bottom))
    }

    private static func hold(_ scrollView: NSScrollView) {
        if scrollView.verticalScrollElasticity != .none { scrollView.verticalScrollElasticity = .none }
        if scrollView.horizontalScrollElasticity != .none { scrollView.horizontalScrollElasticity = .none }
        let clip = scrollView.contentView
        guard !held.contains(clip) else { return }
        held.add(clip)
        clip.postsBoundsChangedNotifications = true
        NotificationCenter.default.addObserver(
            forName: NSView.boundsDidChangeNotification, object: clip, queue: nil
        ) { [weak scrollView] _ in
            MainActor.assumeIsolated { scrollView.map(holdInside) }
        }
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        enclosingScrollView.map(Self.hold)
    }

    override func layout() {
        super.layout()
        enclosingScrollView.map(Self.hold)
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }
}
