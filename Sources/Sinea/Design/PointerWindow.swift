import AppKit

final class PointerWindow: NSWindow {
    private static let pointerEvents: Set<NSEvent.EventType> = [
        .mouseMoved, .mouseEntered, .mouseExited, .cursorUpdate, .leftMouseDown, .leftMouseUp, .scrollWheel,
    ]

    override init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing: NSWindow.BackingStoreType, defer flag: Bool) {
        super.init(contentRect: contentRect, styleMask: style, backing: backing, defer: flag)
        acceptsMouseMovedEvents = true
    }

    override func sendEvent(_ event: NSEvent) {
        super.sendEvent(event)
        guard Self.pointerEvents.contains(event.type), event.window === self else { return }
        if showsPointingHand(at: event.locationInWindow) { NSCursor.pointingHand.set() }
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
