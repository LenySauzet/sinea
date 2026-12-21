import AppKit
import SineaCore
import SwiftUI
import Testing

@testable import Sinea

@Suite(.enabled(if: WidgetStage.output != nil), .serialized)
struct ShellRehearsal {
    @Test(arguments: [false, true]) func hub(dark: Bool) async {
        let fresh = ShellFixture()
        let used = ShellFixture()
        used.populateHub()
        for section in HubSection.allCases {
            for (state, fixture) in [("empty", fresh), ("populated", used)] where section != .gestures || state == "populated" {
                fixture.hub.section = section
                let window = HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow()
                window.setContentSize(Metrics.Hub.idealSize)
                await ShellStage.film(window, "hub-\(section.rawValue)-\(state)", dark: dark)
            }
        }
    }

    @Test func hubPracticeStates() async {
        let english = ShellFixture()
        english.settings.language = .english
        english.hub.section = .practice
        let englishWindow = HubWindow(model: english.hub) { english.hubView }.makeWindow()
        englishWindow.setContentSize(Metrics.Hub.idealSize)
        await ShellStage.film(englishWindow, "hub-practice-english", dark: false)
        let active = ShellFixture()
        active.populateHub()
        active.hubActions.isPracticing = { true }
        active.hub.section = .practice
        let activeWindow = HubWindow(model: active.hub) { active.hubView }.makeWindow()
        activeWindow.setContentSize(Metrics.Hub.idealSize)
        await ShellStage.film(activeWindow, "hub-practice-active", dark: true)
        let gestures = ShellFixture()
        gestures.settings.opensWithSwipe = false
        gestures.hub.section = .gestures
        let window = HubWindow(model: gestures.hub) { gestures.hubView }.makeWindow()
        window.setFrameAutosaveName("")
        window.setContentSize(Metrics.Hub.minimumSize)
        await ShellStage.film(window, "hub-gestures-narrow", dark: false)
        let size = NSSize(width: Metrics.Hub.idealSize.width - Metrics.Hub.sidebarWidth, height: 2_300)
        let page = NSHostingView(
            rootView: GesturesSection(settings: gestures.settings, showWelcome: {}).frame(width: size.width, height: size.height))
        let pageWindow = NSWindow(
            contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless], backing: .buffered, defer: false)
        pageWindow.contentView = page
        pageWindow.appearance = NSAppearance(named: .darkAqua)
        pageWindow.setFrameOrigin(NSPoint(x: -9000, y: -9000))
        pageWindow.orderFrontRegardless()
        try? await Task.sleep(for: .milliseconds(600))
        let rep = page.bitmapImageRepForCachingDisplay(in: page.bounds)!
        page.cacheDisplay(in: page.bounds, to: rep)
        ShellStage.write(rep, "hub-gestures-page-dark")
        pageWindow.orderOut(nil)
    }

    @Test(arguments: [false, true]) func settings(dark: Bool) async {
        let fixture = ShellFixture()
        for tab in [SettingsTab.general, .permissions, .privacy] {
            tab.select()
            await ShellStage.film(ShellStage.window(fixture.settingsView, title: tab.title), "settings-\(tab.rawValue)", dark: dark)
        }
        SettingsTab.general.select()
    }

    @Test func onboarding() async {
        let fixture = ShellFixture()
        for step in [OnboardingStep.welcome, .permissions, .trackpad, .done] {
            fixture.onboarding.step = step
            let window = OnboardingWindow(model: fixture.onboarding) { fixture.onboardingView }.makeWindow()
            await ShellStage.film(window, "onboarding-\(step.rawValue)-\(step)", dark: true)
        }
    }

    @Test func menuBarIcon() {
        let icon = MenuBarIcon(bundle: MenuBarIconTests.resources)
        for scale in [1, 2] {
            for dark in [false, true] {
                let size = NSSize(width: 64, height: 24)
                let rep = NSBitmapImageRep(
                    bitmapDataPlanes: nil, pixelsWide: Int(size.width) * scale, pixelsHigh: Int(size.height) * scale, bitsPerSample: 8,
                    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
                rep.size = size
                NSGraphicsContext.saveGraphicsState()
                NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
                (dark ? NSColor(white: 0.13, alpha: 1) : NSColor(white: 0.93, alpha: 1)).setFill()
                NSRect(origin: .zero, size: size).fill()
                for (index, paused) in [false, true].enumerated() {
                    let glyph = NSImage(size: Metrics.MenuBarIcon.canvas, flipped: false) { rect in
                        icon.image(isPaused: paused).draw(in: rect)
                        (dark ? NSColor.white : NSColor.black.withAlphaComponent(0.85)).setFill()
                        rect.fill(using: .sourceAtop)
                        return true
                    }
                    glyph.draw(in: NSRect(x: 8 + CGFloat(index) * 30, y: 3, width: 18, height: 18))
                }
                NSGraphicsContext.restoreGraphicsState()
                ShellStage.write(rep, "menubar-icon-\(scale)x-\(dark ? "dark" : "light")")
            }
        }
    }
}
