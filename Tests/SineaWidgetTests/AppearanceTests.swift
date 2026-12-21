import AppKit
import Testing

@testable import Sinea

@Suite(.serialized)
struct AppearanceTests {
    @Test func mapsEachChoiceToAnAppAppearance() {
        #expect(Appearance.dark.windowAppearance?.name == .darkAqua)
        #expect(Appearance.light.windowAppearance?.name == .aqua)
        #expect(Appearance.system.windowAppearance == nil)
    }

    @Test func hubFollowsTheAppAppearanceThroughRepeatedSwitches() {
        _ = NSApplication.shared
        let saved = NSApp.appearance
        defer { NSApp.appearance = saved }
        NSApp.appearance = nil
        let system = NSApp.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua])
        let fixture = ShellFixture()
        let window = HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow()
        #expect(window.appearance == nil)
        for choice in [Appearance.dark, .light, .dark, .light, .system, .dark, .system] {
            NSApp.appearance = choice.windowAppearance
            let expected = choice == .system ? system : choice.windowAppearance?.name
            #expect(window.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == expected)
            #expect(window.appearance == nil)
        }
    }
}
