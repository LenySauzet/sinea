import AppKit
import QuartzCore

final class RigidScrollEdgesView: NSView {
    private static let settleDuration: TimeInterval = 1
    private static let tolerance: CGFloat = 1
    private static let scrolled = NSHashTable<NSScrollView>.weakObjects()
    private static let settler = Settler()
    private static var settleLink: CADisplayLink?
    private static var lastScroll = Date.distantPast

    static func holdEdges(after event: NSEvent) {
        guard event.type == .scrollWheel, let window = event.window as? PointerWindow else { return }
        if event.phase == .mayBegin || event.phase == .began || scrolled.count == 0 {
            track(in: window, at: event.locationInWindow)
        }
        scrolled.allObjects.forEach(holdInside)
        lastScroll = .now
        if settleLink == nil, let view = window.contentView {
            let link = view.displayLink(target: settler, selector: #selector(Settler.tick))
            link.add(to: .main, forMode: .common)
            settleLink = link
        }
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
                lock(scrollView)
                scrolled.add(scrollView)
            }
            view = current.superview
        }
    }

    static func holdInside(_ scrollView: NSScrollView) {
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

    private static func lock(_ scrollView: NSScrollView) {
        if scrollView.verticalScrollElasticity != .none { scrollView.verticalScrollElasticity = .none }
        if scrollView.horizontalScrollElasticity != .none { scrollView.horizontalScrollElasticity = .none }
    }

    private final class Settler: NSObject {
        @objc func tick(_ link: CADisplayLink) {
            RigidScrollEdgesView.scrolled.allObjects.forEach(RigidScrollEdgesView.holdInside)
            guard Date.now.timeIntervalSince(RigidScrollEdgesView.lastScroll) > RigidScrollEdgesView.settleDuration else { return }
            link.invalidate()
            RigidScrollEdgesView.settleLink = nil
        }
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        enclosingScrollView.map(Self.lock)
    }

    override func layout() {
        super.layout()
        enclosingScrollView.map(Self.lock)
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }
}
