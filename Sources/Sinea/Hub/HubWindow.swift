import Observation
import SwiftUI

final class HubWindow: NSObject, NSWindowDelegate {
    static let identifier = NSUserInterfaceItemIdentifier("hub")

    let model: HubModel
    private let plates: Bundle
    private let makeView: () -> HubView
    private(set) var window: NSWindow?

    init(model: HubModel, plates: Bundle = .main, makeView: @escaping () -> HubView) {
        self.model = model
        self.plates = plates
        self.makeView = makeView
    }

    func show(_ section: HubSection? = nil) {
        if let section { model.show(section) }
        let window = window ?? makeWindow()
        self.window = window
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    func showSettings(_ tab: SettingsTab?) {
        model.showSettings(tab)
        show()
    }

    func windowWillClose(_ notification: Notification) {
        model.showsSettings = false
        window = nil
    }

    func makeWindow() -> NSWindow {
        let hands = PointingHands()
        let hosting = NSHostingController(
            rootView: makeView().modifier(TooltipBounds()).environment(\.pointingHands, hands).environment(\.plateBundle, plates))
        hosting.sceneBridgingOptions = [.title]
        hosting.view.setFrameSize(Metrics.Hub.idealSize)
        let window = PointerWindow(contentViewController: hosting)
        window.pointingHands = hands
        window.identifier = Self.identifier
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.toolbar = NSToolbar(identifier: "hub")
        window.toolbarStyle = .unified
        window.isMovableByWindowBackground = true
        window.backgroundColor = NSColor(Palette.Surface.base)
        window.isReleasedWhenClosed = false
        window.isRestorable = false
        window.contentMinSize = Metrics.Hub.minimumSize
        window.setContentSize(Metrics.Hub.idealSize)
        window.delegate = self
        if !window.setFrameUsingName("Hub") { window.center() }
        window.setFrameAutosaveName("Hub")
        showSectionTitle(in: window)
        window.contentView?.layoutSubtreeIfNeeded()
        return window
    }

    private func showSectionTitle(in window: NSWindow) {
        window.title = withObservationTracking {
            model.section.title
        } onChange: { [weak self, weak window] in
            Task { @MainActor in
                if let window { self?.showSectionTitle(in: window) }
            }
        }
    }
}
