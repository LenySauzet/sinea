import AppKit
import SwiftUI
import Testing

@testable import Sinea

@Suite(.serialized)
struct OutsideClickTests {
    @MainActor final class Counter {
        var clicks = 0
    }

    @Test func clicksOutsideTheViewRunTheActionAndClicksInsideDoNot() async {
        _ = NSApplication.shared
        let counter = Counter()
        let content = VStack(spacing: 0) {
            Color.red.frame(width: 200, height: 100).onClickOutside { counter.clicks += 1 }
            Color.blue.frame(width: 200, height: 100)
        }
        let window = NSWindow(
            contentRect: NSRect(x: -9000, y: -9000, width: 200, height: 200), styleMask: .borderless, backing: .buffered, defer: false)
        window.contentView = NSHostingView(rootView: content)
        window.orderFrontRegardless()
        let outside = NSPoint(x: 100, y: 50)
        for _ in 0..<40 where counter.clicks == 0 {
            try? await Task.sleep(for: .milliseconds(50))
            click(at: outside, in: window)
        }
        counter.clicks = 0
        click(at: NSPoint(x: 100, y: 150), in: window)
        #expect(counter.clicks == 0)
        click(at: outside, in: window)
        #expect(counter.clicks == 1)
        window.orderOut(nil)
    }

    private func click(at point: NSPoint, in window: NSWindow) {
        let event = NSEvent.mouseEvent(
            with: .leftMouseDown, location: point, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
            windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!
        NSApp.sendEvent(event)
    }
}
