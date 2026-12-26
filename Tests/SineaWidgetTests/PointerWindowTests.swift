import AppKit
import Testing

@testable import Sinea

@Suite(.serialized)
struct PointerWindowTests {
    @Test func aScrolledAwayControlLeavesNoHandBehind() async throws {
        let fixture = ShellFixture()
        fixture.populateHub()
        _ = NSApplication.shared
        let window = try await shown(HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow())
        defer { window.orderOut(nil) }
        let panelTop = (window.contentView?.bounds.height ?? 0) - Metrics.Hub.titlebarHeight
        let scrollView = try #require(Self.scrollViews(in: window.contentView!).max { $0.bounds.height < $1.bounds.height })
        let clip = scrollView.contentView
        clip.scroll(to: NSPoint(x: 0, y: -clip.contentInsets.top + 400))
        scrollView.reflectScrolledClipView(clip)
        try await Task.sleep(for: .milliseconds(400))
        let content = window.pointingHandFrames.filter { $0.minX > Metrics.Hub.sidebarWidth + 1 }
        #expect(content.contains { $0.maxY < panelTop })
        #expect(content.allSatisfy { $0.maxY <= panelTop + 1 || $0.minY >= panelTop - 1 })
    }

    private static func scrollViews(in view: NSView) -> [NSScrollView] {
        (view as? NSScrollView).map { [$0] } ?? view.subviews.flatMap(scrollViews)
    }

    @Test func showsTheHandOnlyOverControls() async throws {
        let window = try await shown(hubWindow())
        defer { window.orderOut(nil) }
        let hands = window.pointingHandFrames
        #expect(hands.count >= HubSection.allCases.count)
        #expect(hands.allSatisfy { $0.width < 300 && $0.height < 60 })
        let row = hands[0]
        #expect(window.showsPointingHand(at: NSPoint(x: row.midX, y: row.midY)))
        #expect(!window.showsPointingHand(at: NSPoint(x: window.frame.width * 0.6, y: window.frame.height * 0.45)))
        #expect(window.acceptsMouseMovedEvents)
    }

    @Test func winsBackTheHandFromAWindowThatResetsTheArrow() async throws {
        let window = try await shown(hubWindow())
        defer { window.orderOut(nil) }
        let row = try #require(window.pointingHandFrames.first)
        let control = window.convertPoint(toScreen: NSPoint(x: row.midX, y: row.midY))
        NSCursor.pointingHand.set()
        NSCursor.arrow.set()
        window.reassertPointingHand(atScreenPoint: control)
        #expect(NSCursor.current == NSCursor.pointingHand)
        window.reassertPointingHand(
            atScreenPoint: window.convertPoint(toScreen: NSPoint(x: window.frame.width * 0.6, y: window.frame.height * 0.45)))
        #expect(NSCursor.current == NSCursor.arrow)
    }

    @Test func settingsHideTheHandOfTheDashboardBehind() async throws {
        let fixture = ShellFixture()
        _ = NSApplication.shared
        let closed = try await shown(HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow())
        let dashboard = Set(closed.pointingHandFrames.map(\.debugDescription))
        closed.orderOut(nil)
        fixture.hub.showSettings(.general)
        let open = try await shown(HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow())
        defer { open.orderOut(nil) }
        let content = open.pointingHandFrames.filter { $0.minX > Metrics.Hub.sidebarWidth }
        #expect(!content.isEmpty)
        #expect(content.allSatisfy { !dashboard.contains($0.debugDescription) || $0.minY > open.frame.height - 60 })
    }

    @Test func anOpenPopoverKeepsTheHandOnlyOnItsOwnRows() async throws {
        let fixture = ShellFixture()
        _ = NSApplication.shared
        let closed = try await shown(HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow())
        let dashboard = Set(closed.pointingHandFrames.map(\.debugDescription))
        closed.orderOut(nil)
        fixture.hub.titlebarPopover = .menu
        let open = try await shown(HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow())
        defer { open.orderOut(nil) }
        #expect(!open.pointingHandFrames.isEmpty)
        #expect(open.pointingHandFrames.allSatisfy { !dashboard.contains($0.debugDescription) })
    }

    @Test func theWelcomeTourShowsTheHandOnItsButtons() async throws {
        let fixture = ShellFixture()
        _ = NSApplication.shared
        let window = try await shown(OnboardingWindow(model: fixture.onboarding) { fixture.onboardingView }.makeWindow())
        defer { window.orderOut(nil) }
        #expect(!window.pointingHandFrames.isEmpty)
        #expect(window.pointingHandFrames.allSatisfy { $0.width < 400 && $0.height < 80 })
    }

    @Test func theAppIsTheApplicationThatReassertsTheHand() throws {
        let plist = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Support/Info.plist")
        let info = try #require(NSDictionary(contentsOf: plist))
        let name = try #require(info["NSPrincipalClass"] as? String)
        #expect(NSClassFromString(name) == SineaApplication.self)
    }

    private func hubWindow() -> NSWindow {
        _ = NSApplication.shared
        let fixture = ShellFixture()
        return HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow()
    }

    private func shown(_ window: NSWindow) async throws -> PointerWindow {
        let pointerWindow = try #require(window as? PointerWindow)
        window.setFrameOrigin(NSPoint(x: -9000, y: -9000))
        window.orderFrontRegardless()
        try? await Task.sleep(for: .milliseconds(900))
        window.contentView?.layoutSubtreeIfNeeded()
        return pointerWindow
    }
}
