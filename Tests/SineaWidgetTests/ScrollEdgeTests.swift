import AppKit
import Testing

@testable import Sinea

@Suite(.serialized)
struct ScrollEdgeTests {
    @Test(arguments: HubSection.allCases)
    func hubPagesStopAtTheirEdges(section: HubSection) {
        let fixture = ShellFixture()
        fixture.populateHub()
        fixture.hub.section = section
        _ = NSApplication.shared
        let window = HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow()
        expectRigid(window)
    }

    @Test func settingsStopsAtItsEdges() {
        let fixture = ShellFixture()
        _ = NSApplication.shared
        fixture.hub.showSettings(.general)
        let window = HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow()
        expectRigid(window)
    }

    private func expectRigid(_ window: NSWindow) {
        window.contentView?.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
        window.contentView?.layoutSubtreeIfNeeded()
        let scrollViews = window.contentView.map(Self.scrollViews) ?? []
        #expect(!scrollViews.isEmpty)
        for scrollView in scrollViews {
            #expect(scrollView.verticalScrollElasticity == .none)
        }
    }

    private static func scrollViews(in view: NSView) -> [NSScrollView] {
        (view as? NSScrollView).map { [$0] } ?? view.subviews.flatMap(scrollViews)
    }

    @Test func aScrollGestureLocksAndHoldsTheScrollViewUnderThePointer() throws {
        let fixture = ShellFixture()
        _ = NSApplication.shared
        fixture.hub.showSettings(.general)
        let window = HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow()
        expectRigid(window)
        let scrollView = try #require(window.contentView.map(Self.scrollViews)?.last)
        scrollView.verticalScrollElasticity = .allowed
        RigidScrollEdgesView.track(
            in: window, at: scrollView.convert(NSPoint(x: scrollView.bounds.midX, y: scrollView.bounds.midY), to: nil))
        #expect(scrollView.verticalScrollElasticity == .none)
        let clip = scrollView.contentView
        clip.scroll(to: NSPoint(x: 0, y: -60))
        RigidScrollEdgesView.holdInside(scrollView)
        #expect(clip.bounds.origin.y == -clip.contentInsets.top)
    }

    @Test func clampingKeepsAnOriginInsideItsDocument() {
        let insets = NSEdgeInsets(top: 46, left: 0, bottom: 0, right: 0)
        let bounds = NSSize(width: 100, height: 200)
        let document = NSSize(width: 100, height: 300)
        #expect(RigidScrollEdgesView.clamped(NSPoint(x: 0, y: -60), bounds: bounds, document: document, insets: insets).y == -46)
        #expect(RigidScrollEdgesView.clamped(NSPoint(x: 0, y: 140), bounds: bounds, document: document, insets: insets).y == 100)
        #expect(RigidScrollEdgesView.clamped(NSPoint(x: 0, y: 40), bounds: bounds, document: document, insets: insets).y == 40)
        #expect(
            RigidScrollEdgesView.clamped(NSPoint(x: 0, y: 10), bounds: bounds, document: NSSize(width: 100, height: 50), insets: insets).y
                == -46)
    }
}
