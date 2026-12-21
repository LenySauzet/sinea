import AppKit

final class PointingHandView: NSView {
    private var area: NSTrackingArea?
    private var isInside = false

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let area { removeTrackingArea(area) }
        let area = NSTrackingArea(
            rect: .zero, options: [.mouseEnteredAndExited, .mouseMoved, .activeInKeyWindow, .inVisibleRect], owner: self)
        addTrackingArea(area)
        self.area = area
    }

    override func mouseEntered(with event: NSEvent) {
        isInside = true
        NSCursor.pointingHand.set()
    }

    override func mouseMoved(with event: NSEvent) {
        if isInside { NSCursor.pointingHand.set() }
    }

    override func mouseExited(with event: NSEvent) {
        isInside = false
        NSCursor.arrow.set()
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil, isInside {
            isInside = false
            NSCursor.arrow.set()
        }
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }
}
