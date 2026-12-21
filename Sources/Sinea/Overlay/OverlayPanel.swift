import AppKit

final class OverlayPanel: NSPanel {
    private(set) var isLendingKey = false
    private var acceptsKey = false

    init(contentView: NSView) {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        self.contentView = contentView
        level = .statusBar
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        isFloatingPanel = true
        hidesOnDeactivate = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        appearance = NSAppearance(named: .darkAqua)
        isMovable = false
        animationBehavior = .none
        acceptsMouseMovedEvents = true
        ignoresMouseEvents = true
    }

    override var canBecomeKey: Bool { acceptsKey }

    override var canBecomeMain: Bool { false }

    func takeKey() {
        acceptsKey = true
        makeKeyAndOrderFront(nil)
        makeFirstResponder(contentView)
    }

    func relinquishKey() {
        acceptsKey = false
        orderOut(nil)
        orderFrontRegardless()
    }

    func lendKey() {
        isLendingKey = true
        relinquishKey()
        isLendingKey = false
    }
}
