import SwiftUI
import Testing

@testable import Sinea

struct HubPopoverTests {
    private let window = CGRect(x: 0, y: 0, width: 980, height: 700)
    private let size = CGSize(width: 236, height: 180)

    @Test func opensUnderItsButtonAlignedToTheChosenEdge() {
        let button = CGRect(x: 600, y: 12, width: 32, height: 28)
        let trailing = HubPopoverLayout.frame(of: size, under: button, alignment: .trailing, in: window)
        #expect(trailing.maxX == button.maxX)
        #expect(trailing.minY == button.maxY + Metrics.Popover.gap)
        #expect(HubPopoverLayout.frame(of: size, under: button, alignment: .leading, in: window).minX == button.minX)
        #expect(HubPopoverLayout.frame(of: size, under: button, alignment: .center, in: window).midX == button.midX)
    }

    @Test func staysInsideTheWindow() {
        let nearRight = CGRect(x: 940, y: 12, width: 32, height: 28)
        #expect(HubPopoverLayout.frame(of: size, under: nearRight, alignment: .leading, in: window).maxX == 980 - Metrics.Popover.margin)
        let nearLeft = CGRect(x: 10, y: 12, width: 32, height: 28)
        #expect(HubPopoverLayout.frame(of: size, under: nearLeft, alignment: .trailing, in: window).minX == Metrics.Popover.margin)
        let wide = CGSize(width: 2_000, height: 100)
        #expect(HubPopoverLayout.frame(of: wide, under: nearRight, alignment: .trailing, in: window).minX == Metrics.Popover.margin)
    }

    @Test func arrowKeysWalkTheSelectableRowsAndWrap() {
        var navigation = HubMenuNavigation(selectable: ["light", "dark", "system"])
        #expect(navigation.highlighted == nil)
        navigation.move(.down)
        #expect(navigation.highlighted == "light")
        navigation.move(.up)
        #expect(navigation.highlighted == "system")
        navigation.move(.down)
        #expect(navigation.highlighted == "light")
        navigation.move(.down)
        #expect(navigation.highlighted == "dark")
        var fromBelow = HubMenuNavigation(selectable: ["light", "dark", "system"])
        fromBelow.move(.up)
        #expect(fromBelow.highlighted == "system")
        var empty = HubMenuNavigation(selectable: [])
        empty.move(.down)
        #expect(empty.highlighted == nil)
    }

    @Test func hoverAndKeysShareOneHighlight() {
        var navigation = HubMenuNavigation(selectable: ["whats-new", "export", "quit"], highlighted: "header")
        #expect(navigation.highlighted == nil)
        navigation.hover("export", isHovered: true)
        navigation.move(.down)
        #expect(navigation.highlighted == "quit")
        navigation.hover("export", isHovered: false)
        #expect(navigation.highlighted == "quit")
        navigation.hover("quit", isHovered: false)
        #expect(navigation.highlighted == nil)
        navigation.hover("header", isHovered: true)
        #expect(navigation.highlighted == nil)
    }

    @Test func theAppearanceMenuChecksTheCurrentChoice() {
        let settings = SettingsStore(defaults: MemoryDefaults())
        settings.appearance = .dark
        let items = AppearanceButton(settings: settings, isPresented: .constant(false)).items
        #expect(items.map(\.id) == ["light", "dark", "system"])
        #expect(items.map(\.title) == ["Light", "Dark", "System"])
        #expect(items.filter(\.isChecked).map(\.id) == ["dark"])
        if case .action(let choose) = items[2].kind { choose() }
        #expect(settings.appearance == .system)
    }

    @Test func shortcutsReadAsMenuGlyphs() {
        #expect(KeyboardShortcut("q", modifiers: .command).glyphs == "⌘Q")
        #expect(KeyboardShortcut(.space, modifiers: [.option, .control]).glyphs == "⌃⌥ Space")
    }
}
