import AppKit

final class PointingHandView: NSView {
    private static var hovered = Set<ObjectIdentifier>()
    private var area: NSTrackingArea?

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let area { removeTrackingArea(area) }
        let area = NSTrackingArea(
            rect: .zero, options: [.mouseEnteredAndExited, .mouseMoved, .cursorUpdate, .activeInKeyWindow, .inVisibleRect], owner: self)
        addTrackingArea(area)
        self.area = area
    }

    override func mouseEntered(with event: NSEvent) {
        Self.hovered.insert(ObjectIdentifier(self))
        NSCursor.pointingHand.set()
    }

    override func mouseMoved(with event: NSEvent) {
        if isHovered { NSCursor.pointingHand.set() }
    }

    override func cursorUpdate(with event: NSEvent) {
        if isHovered { NSCursor.pointingHand.set() }
    }

    override func mouseExited(with event: NSEvent) {
        leave()
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil { leave() }
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }

    private var isHovered: Bool {
        Self.hovered.contains(ObjectIdentifier(self))
    }

    private func leave() {
        guard Self.hovered.remove(ObjectIdentifier(self)) != nil else { return }
        if Self.hovered.isEmpty { NSCursor.arrow.set() }
    }
}
