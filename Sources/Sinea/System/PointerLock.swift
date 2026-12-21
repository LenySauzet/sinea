import CoreGraphics

final class PointerLock {
    private static let pinnedEvents: [CGEventType] = [.mouseMoved, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged]

    private lazy var tap = EventTap(location: .cghidEventTap, events: Self.pinnedEvents) { [unowned self] _, event in
        pin(event)
        return true
    }
    private var anchor: CGPoint?

    func lock() {
        guard anchor == nil, let location = CGEvent(source: nil)?.location else { return }
        anchor = location
        CGAssociateMouseAndMouseCursorPosition(0)
        tap.enable()
    }

    func unlock() {
        guard anchor != nil else { return }
        anchor = nil
        CGAssociateMouseAndMouseCursorPosition(1)
        tap.disable()
    }

    private func pin(_ event: CGEvent) {
        guard let anchor else { return }
        event.location = anchor
        event.setIntegerValueField(.mouseEventDeltaX, value: 0)
        event.setIntegerValueField(.mouseEventDeltaY, value: 0)
        CGWarpMouseCursorPosition(anchor)
    }
}
