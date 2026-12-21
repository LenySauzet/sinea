import SwiftUI

final class OnboardingWindow: NSObject, NSWindowDelegate {
    static let identifier = NSUserInterfaceItemIdentifier("onboarding")

    let model: OnboardingModel
    private let makeView: () -> OnboardingView
    private(set) var window: NSWindow?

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
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    func close() {
        window?.close()
    }

    func windowWillClose(_ notification: Notification) {
        window = nil
    }

    func makeWindow() -> NSWindow {
        let window = NSWindow(contentViewController: NSHostingController(rootView: makeView()))
        window.identifier = Self.identifier
        window.styleMask = [.titled, .closable, .fullSizeContentView]
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.title = "Welcome to Sinea"
        window.appearance = NSAppearance(named: .darkAqua)
        window.backgroundColor = NSColor(Palette.Surface.canvas)
        window.isReleasedWhenClosed = false
        window.isRestorable = false
        window.delegate = self
        window.center()
        return window
    }
}
