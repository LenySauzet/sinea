import AppKit
import SineaCore
import SwiftUI

struct PointerSurface: NSViewRepresentable {
    let layoutSize: Point
    let onInput: (KeyboardInput) -> Void

    func makeNSView(context: Context) -> PointerTrackingView {
        PointerTrackingView()
    }

    func updateNSView(_ view: PointerTrackingView, context: Context) {
        view.layoutSize = layoutSize
        view.onInput = onInput
    }
}

final class PointerTrackingView: NSView {
    var layoutSize = Point(1, 1)
    var onInput: ((KeyboardInput) -> Void)?
    private var isClicking = false
    private var isPressing = false
    private var isInside = false
    private var monitors: [Any] = []

    override var isFlipped: Bool { true }

    override var mouseDownCanMoveWindow: Bool { false }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(
            NSTrackingArea(rect: .zero, options: [.mouseMoved, .mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self))
    }

    override func mouseMoved(with event: NSEvent) {
        reportCurrentPointer()
    }

    override func mouseExited(with event: NSEvent) {
        reportCurrentPointer()
    }

    override func viewWillMove(toWindow newWindow: NSWindow?) {
        super.viewWillMove(toWindow: newWindow)
        monitors.forEach(NSEvent.removeMonitor)
        monitors = []
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard window != nil else { return }
        monitors = [
            NSEvent.addLocalMonitorForEvents(matching: .mouseMoved) { [weak self] event in
                MainActor.assumeIsolated { self?.reportCurrentPointer() }
                return event
            },
            NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved) { [weak self] _ in
                MainActor.assumeIsolated { self?.reportCurrentPointer() }
            },
        ].compactMap { $0 }
        Task { @MainActor [weak self] in self?.reportCurrentPointer() }
    }

    override func mouseDown(with event: NSEvent) {
        isClicking = false
        onInput?(.pressed(point(of: event)))
    }

    override func pressureChange(with event: NSEvent) {
        guard event.stage >= 1 else {
            if isPressing { onInput?(.unclicked) }
            isPressing = false
            return
        }
        isPressing = true
        guard !isClicking else { return }
        isClicking = true
        onInput?(.clicked)
    }

    override func mouseDragged(with event: NSEvent) {
        onInput?(.dragged(point(of: event)))
    }

    override func mouseUp(with event: NSEvent) {
        onInput?(.released(point(of: event)))
    }

    private func reportCurrentPointer() {
        guard let window else { return }
        let location = convert(window.convertPoint(fromScreen: NSEvent.mouseLocation), from: nil)
        if bounds.contains(location) {
            isInside = true
            onInput?(.hovered(point(at: location)))
        } else if isInside {
            isInside = false
            onInput?(.hovered(nil))
        }
    }

    private func point(of event: NSEvent) -> Point {
        point(at: convert(event.locationInWindow, from: nil))
    }

    private func point(at location: NSPoint) -> Point {
        guard bounds.width > 0, bounds.height > 0 else { return .zero }
        return Point(Float(location.x / bounds.width), Float(location.y / bounds.height)) * layoutSize
    }
}
