import AppKit
import Testing

@testable import Sinea

struct WelcomeWindowTests {
    @Test func closingTheWindowCountsAsSeen() {
        let defaults = MemoryDefaults()
        let welcome = WelcomeWindow(defaults: defaults)
        #expect(!welcome.hasBeenSeen)
        welcome.windowWillClose(Notification(name: NSWindow.willCloseNotification))
        #expect(welcome.hasBeenSeen)
        #expect(WelcomeWindow(defaults: defaults).hasBeenSeen)
    }
}
