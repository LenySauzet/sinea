import AppKit

final class PointerWindow: NSWindow {
    private static let pointerEvents: Set<NSEvent.EventType> = [
        .mouseMoved, .mouseEntered, .mouseExited, .cursorUpdate, .leftMouseDown, .leftMouseUp, .scrollWheel,
    ]

    override var acceptsMouseMovedEvents: Bool {
        get { true }
        set {}
    }

    override func sendEvent(_ event: NSEvent) {
        super.sendEvent(event)
        guard Self.pointerEvents.contains(event.type), isKeyWindow else { return }
        if showsPointingHand(at: mouseLocationOutsideOfEventStream) { NSCursor.pointingHand.set() }
    }

    func showsPointingHand(at point: NSPoint) -> Bool {
        pointingHandFrames.contains { $0.contains(point) }
    }

    var pointingHandFrames: [NSRect] {
        guard let root = contentView?.superview else { return [] }
        return Self.handFrames(in: root)
    }

    private static func handFrames(in view: NSView) -> [NSRect] {
        guard !view.isHidden, view.alphaValue > 0 else { return [] }
        if view is PointingHandView {
            let visible = view.bounds.intersection(view.visibleRect)
            return visible.isEmpty ? [] : [view.convert(visible, to: nil)]
        }
        return view.subviews.flatMap(handFrames)
    }
}
