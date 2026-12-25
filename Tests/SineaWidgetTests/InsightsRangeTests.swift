import AppKit
import Testing

@testable import Sinea

@Suite(.serialized)
struct InsightsRangeTests {
    @Test func everyClickOnTheRangeOpensItsMenuAndChangesTheFigures() async throws {
        _ = NSApplication.shared
        let fixture = ShellFixture()
        fixture.populateHub()
        fixture.hub.insightsRange = .month
        fixture.hub.section = .insights
        let window = try #require(HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow() as? PointerWindow)
        window.setContentSize(Metrics.Hub.idealSize)
        window.setFrameOrigin(NSPoint(x: -9000, y: -9000))
        window.orderFrontRegardless()
        defer { window.orderOut(nil) }
        try await Task.sleep(for: .milliseconds(900))
        var rendered = render(window)

        for range in [InsightsRange.week, .year, .allTime, .month] {
            try await click(try #require(rangeControl(in: window)), in: window)
            let rows = window.pointingHandFrames.sorted { $0.maxY > $1.maxY }
            try #require(rows.count == InsightsRange.allCases.count, "the range menu opens on every click")
            try await click(rows[try #require(InsightsRange.allCases.firstIndex(of: range))], in: window)
            #expect(fixture.hub.insightsRange == range)
            let next = render(window)
            #expect(next != rendered)
            rendered = next
        }
    }

    private func rangeControl(in window: PointerWindow) -> NSRect? {
        let panelTop = (window.contentView?.bounds.height ?? 0) - Metrics.Hub.titlebarHeight
        return window.pointingHandFrames.filter { $0.maxY < panelTop && $0.minY > panelTop - 80 && $0.minX > Metrics.Hub.sidebarWidth }
            .max { $0.maxX < $1.maxX }
    }

    private func click(_ frame: NSRect, in window: NSWindow) async throws {
        let point = NSPoint(x: frame.midX, y: frame.midY)
        for (type, pressure) in [(NSEvent.EventType.leftMouseDown, Float(1)), (.leftMouseUp, 0)] {
            let event = try #require(
                NSEvent.mouseEvent(
                    with: type, location: point, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                    windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: pressure))
            window.sendEvent(event)
            try await Task.sleep(for: .milliseconds(60))
        }
        try await Task.sleep(for: .milliseconds(400))
    }

    private func render(_ window: NSWindow) -> Data? {
        guard let view = window.contentView, let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return nil }
        view.cacheDisplay(in: view.bounds, to: rep)
        return rep.tiffRepresentation
    }
}
