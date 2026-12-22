import AppKit
import Testing

@testable import Sinea

@Suite(.serialized)
struct WindowLayoutTests {
    @Test func onboardingIsLaidOutAtItsFinalSizeBeforeItShows() {
        let fixture = ShellFixture()
        _ = NSApplication.shared
        let window = OnboardingWindow(model: fixture.onboarding) { fixture.onboardingView }.makeWindow()
        expectSettled(window, size: Metrics.Onboarding.size)
    }

    @Test func onboardingArtReachesTheBottomEdgeWhateverTheContentHeight() {
        let fixture = ShellFixture()
        _ = NSApplication.shared
        let window = OnboardingWindow(model: fixture.onboarding) { fixture.onboardingView }.makeWindow()
        let size = Metrics.Onboarding.size
        window.setContentSize(CGSize(width: size.width, height: size.height + 32))
        guard let content = window.contentView else {
            Issue.record("missing content view")
            return
        }
        content.layoutSubtreeIfNeeded()
        let rep = content.bitmapImageRepForCachingDisplay(in: content.bounds)!
        content.cacheDisplay(in: content.bounds, to: rep)
        let bottom = rep.colorAt(x: rep.pixelsWide * 3 / 4, y: rep.pixelsHigh - 4)?.usingColorSpace(.sRGB)
        #expect((bottom?.blueComponent ?? 0) > 0.15)
    }

    @Test func hubIsLaidOutAtItsFinalSizeBeforeItShows() {
        let fixture = ShellFixture()
        fixture.hub.section = .practice
        _ = NSApplication.shared
        let window = HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow()
        expectSettled(window, size: window.contentRect(forFrameRect: window.frame).size)
        #expect(window.frame.width >= Metrics.Hub.minimumSize.width)
    }

    private func expectSettled(_ window: NSWindow, size: CGSize) {
        #expect(!window.isVisible)
        guard let content = window.contentView else {
            Issue.record("missing content view")
            return
        }
        #expect(content.frame.size == size)
        #expect(!content.needsLayout)
        #expect(content.subviews.allSatisfy { !$0.needsLayout && $0.frame.size != .zero })
    }
}
