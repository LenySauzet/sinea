import AppKit

enum PointerGlide {
    private static let duration = 0.16
    private static let frameInterval = Duration.milliseconds(8)

    static func glide(to target: NSPoint) async {
        let origin = NSEvent.mouseLocation
        let start = ContinuousClock.now
        while true {
            let elapsed = (ContinuousClock.now - start) / .seconds(duration)
            let progress = min(elapsed, 1)
            let eased = 1 - pow(1 - progress, 3)
            move(to: NSPoint(x: origin.x + (target.x - origin.x) * eased, y: origin.y + (target.y - origin.y) * eased))
            guard progress < 1 else { return }
            try? await Task.sleep(for: frameInterval)
        }
    }

    private static func move(to point: NSPoint) {
        guard let primary = NSScreen.screens.first else { return }
        let position = CGPoint(x: point.x, y: primary.frame.maxY - point.y)
        CGEvent(mouseEventSource: nil, mouseType: .mouseMoved, mouseCursorPosition: position, mouseButton: .left)?.post(tap: .cghidEventTap)
    }
}
