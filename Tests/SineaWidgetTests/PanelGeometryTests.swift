import AppKit
import SineaCore
import Testing

@testable import Sinea

struct PanelGeometryTests {
    private let layout = KeyboardLayout.make(.azerty)

    @Test func centersTheWindowOnTheVisibleFrame() {
        let frame = PanelGeometry.windowFrame(for: layout, in: NSRect(x: 100, y: 40, width: 1001, height: 800))
        #expect(frame.width == Metrics.windowWidth(layout))
        #expect(frame.minY == 40)
        #expect(frame.height == 800)
        #expect(abs(frame.midX - 600.5) <= 0.5)
        #expect(frame.minX == frame.minX.rounded())
    }

    @Test func growsThePillHitAreaWhileHovered() {
        let geometry = PanelGeometry(windowFrame: NSRect(x: 0, y: 0, width: 800, height: 600), layout: layout)
        let resting = geometry.pillFrame(isHovered: false, lift: 0)
        let hovered = geometry.pillFrame(isHovered: true, lift: 0)
        #expect(resting.size == Metrics.pillHoverArea)
        #expect(hovered.size == Metrics.pillHoveredArea)
        #expect(resting.midX == 400)
        #expect(hovered.midX == 400)
        #expect(resting.minY == 0)
    }

    @Test func liftsThePillAboveARevealedDock() {
        let geometry = PanelGeometry(windowFrame: NSRect(x: 0, y: 0, width: 800, height: 600), layout: layout)
        #expect(geometry.pillFrame(isHovered: false, lift: 64).minY == 64)
    }

    @Test func coversThePanelAndItsHintBar() {
        let geometry = PanelGeometry(windowFrame: NSRect(x: 0, y: 20, width: 800, height: 600), layout: layout)
        let panel = geometry.panelFrame(draftHeight: 40, lift: 0)
        let size = Metrics.panelSize(layout, draftHeight: 40)
        #expect(panel.minY == 20 + Metrics.screenMargin)
        #expect(panel.width == size.width)
        #expect(panel.height == size.height + Metrics.islandGap + Metrics.pillSlotHeight)
        #expect(panel.midX == 400)
    }

    @Test func homesThePointerInsideTheKeyboard() {
        let geometry = PanelGeometry(windowFrame: NSRect(x: 0, y: 0, width: 800, height: 600), layout: layout)
        let keyboard = NSRect(
            x: 400 - Metrics.keyboardSize(layout).width / 2,
            y: Metrics.screenMargin + Metrics.panelPadding,
            width: Metrics.keyboardSize(layout).width,
            height: Metrics.keyboardSize(layout).height
        )
        #expect(keyboard.contains(geometry.keyboardHome(lift: 0)))
    }
}
