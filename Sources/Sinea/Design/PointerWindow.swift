import AppKit

final class PointerWindow: NSWindow {
    var pointingHands = PointingHands()
    private static let pointerEvents: Set<NSEvent.EventType> = [
        .mouseMoved, .mouseEntered, .mouseExited, .cursorUpdate, .leftMouseDown, .leftMouseUp,
    ]

    override init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing: NSWindow.BackingStoreType, defer flag: Bool) {
        super.init(contentRect: contentRect, styleMask: style, backing: backing, defer: flag)
        acceptsMouseMovedEvents = true
    }

    static func reassertPointingHand(after event: NSEvent) {
        guard pointerEvents.contains(event.type) || endsScrolling(event) else { return }
        let location = NSEvent.mouseLocation
        let number = NSWindow.windowNumber(at: location, belowWindowWithWindowNumber: 0)
        guard let window = NSApp.window(withWindowNumber: number) as? PointerWindow, window.isKeyWindow else { return }
        window.reassertPointingHand(atScreenPoint: location)
    }

    private static func endsScrolling(_ event: NSEvent) -> Bool {
        guard event.type == .scrollWheel else { return false }
        return event.momentumPhase == .ended || (event.phase == .ended && event.momentumPhase.isEmpty)
    }

    func reassertPointingHand(atScreenPoint point: NSPoint) {
        if showsPointingHand(at: convertPoint(fromScreen: point)) {
            NSCursor.pointingHand.set()
        } else if NSCursor.current == NSCursor.pointingHand {
            NSCursor.arrow.set()
        }
    }

    func showsPointingHand(at point: NSPoint) -> Bool {
        pointingHands.contains(NSPoint(x: point.x, y: contentHeight - point.y))
    }

    var pointingHandFrames: [NSRect] {
        pointingHands.all.map { NSRect(x: $0.minX, y: contentHeight - $0.maxY, width: $0.width, height: $0.height) }
    }

    private var contentHeight: CGFloat {
        contentView?.bounds.height ?? 0
    }
}
