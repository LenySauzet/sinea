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

    @Test func everyScrollEventRestoresRigidEdgesUnderThePointer() throws {
        let fixture = ShellFixture()
        _ = NSApplication.shared
        fixture.hub.showSettings(.general)
        let window = HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow()
        expectRigid(window)
        let scrollView = try #require(window.contentView.map(Self.scrollViews)?.last)
        scrollView.verticalScrollElasticity = .allowed
        RigidScrollEdgesView.lockEdges(
            in: window, at: scrollView.convert(NSPoint(x: scrollView.bounds.midX, y: scrollView.bounds.midY), to: nil))
        #expect(scrollView.verticalScrollElasticity == .none)
    }
}
