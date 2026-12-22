import AppKit
import Testing

@testable import Sinea

struct PointerWindowTests {
    @Test func showsTheHandOnlyOverControls() async {
        _ = NSApplication.shared
        let fixture = ShellFixture()
        let window = HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow()
        guard let pointerWindow = window as? PointerWindow else {
            Issue.record("The hub window is not a PointerWindow")
            return
        }
        window.setFrameOrigin(NSPoint(x: -9000, y: -9000))
        window.orderFrontRegardless()
        defer { window.orderOut(nil) }
        try? await Task.sleep(for: .milliseconds(900))
        window.contentView?.layoutSubtreeIfNeeded()
        let hands = pointerWindow.pointingHandFrames
        #expect(!hands.isEmpty)
        #expect(hands.allSatisfy { $0.width < 300 && $0.height < 60 })
        let row = hands[0]
        #expect(pointerWindow.showsPointingHand(at: NSPoint(x: row.midX, y: row.midY)))
        #expect(!pointerWindow.showsPointingHand(at: NSPoint(x: window.frame.width * 0.6, y: window.frame.height * 0.45)))
        #expect(window.acceptsMouseMovedEvents)
        NSCursor.arrow.set()
        pointerWindow.reassertPointingHand(atScreenPoint: window.convertPoint(toScreen: NSPoint(x: row.midX, y: row.midY)))
        #expect(NSCursor.current == NSCursor.pointingHand)
    }

    @Test func theAppIsTheApplicationThatReassertsTheHand() throws {
        let plist = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Support/Info.plist")
        let info = try #require(NSDictionary(contentsOf: plist))
        let name = try #require(info["NSPrincipalClass"] as? String)
        #expect(NSClassFromString(name) == SineaApplication.self)
    }
}
