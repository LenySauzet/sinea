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

    @Test func aScrollThatBeginsRestoresRigidEdgesSwiftUIReset() throws {
        let fixture = ShellFixture()
        fixture.populateHub()
        _ = NSApplication.shared
        let window = HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow()
        expectRigid(window)
        let scrollView = try #require(window.contentView.map(Self.scrollViews)?.first)
        scrollView.verticalScrollElasticity = .allowed
        let begin = try #require(
            CGEvent(scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 1, wheel1: -4, wheel2: 0, wheel3: 0))
        begin.setIntegerValueField(.scrollWheelEventScrollPhase, value: Int64(CGScrollPhase.began.rawValue))
        RigidScrollEdgesView.lockEdges(before: try #require(NSEvent(cgEvent: begin)))
        #expect(scrollView.verticalScrollElasticity == .none)
    }
}
