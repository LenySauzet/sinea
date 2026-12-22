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
        guard Self.pointerEvents.contains(event.type), isKeyWindow, let contentView else { return }
        if Self.containsPointingHand(at: mouseLocationOutsideOfEventStream, in: contentView) {
            NSCursor.pointingHand.set()
        }
    }

    private static func containsPointingHand(at point: NSPoint, in view: NSView) -> Bool {
        guard !view.isHidden, view.alphaValue > 0 else { return false }
        if view is PointingHandView {
            return view.convert(view.visibleRect, to: nil).contains(point)
        }
        return view.subviews.contains { containsPointingHand(at: point, in: $0) }
    }
}
