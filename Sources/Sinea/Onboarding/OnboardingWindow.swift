import SwiftUI

final class OnboardingWindow: NSObject, NSWindowDelegate {
    static let identifier = NSUserInterfaceItemIdentifier("onboarding")

    let model: OnboardingModel
    private let makeView: () -> OnboardingView
    private(set) var window: NSWindow?
    var didClose: () -> Void = {}

    init(model: OnboardingModel, makeView: @escaping () -> OnboardingView) {
        self.model = model
        self.makeView = makeView
    }

    func showIfNeeded() {
        guard !model.isFinished else { return }
        show()
    }

    func showAgain() {
        model.restart()
        show()
    }

    func show() {
        let window = window ?? makeWindow()
        self.window = window
        SilkCache.shared.prepare(size: Metrics.Onboarding.size, displayScale: window.backingScaleFactor)
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    func close() {
        window?.close()
    }

    func windowWillClose(_ notification: Notification) {
        window = nil
        didClose()
    }

    func makeWindow() -> NSWindow {
        let hands = PointingHands()
        let hosting = NSHostingController(rootView: makeView().modifier(TooltipBounds()).environment(\.pointingHands, hands))
        hosting.sizingOptions = []
        hosting.view.setFrameSize(Metrics.Onboarding.size)
        let window = PointerWindow(
            contentRect: NSRect(origin: .zero, size: Metrics.Onboarding.size), styleMask: [.titled, .closable, .fullSizeContentView],
            backing: .buffered, defer: false)
        window.contentViewController = hosting
        window.pointingHands = hands
        window.identifier = Self.identifier
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.title = "Welcome to Sinea"
        window.appearance = NSAppearance(named: .darkAqua)
        window.backgroundColor = NSColor(Palette.Silk.void)
        window.setContentSize(Metrics.Onboarding.size)
        window.isReleasedWhenClosed = false
        window.isRestorable = false
        window.delegate = self
        window.center()
        window.contentView?.layoutSubtreeIfNeeded()
        return window
    }
}
