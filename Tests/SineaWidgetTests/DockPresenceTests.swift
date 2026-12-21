import AppKit
import Testing

@testable import Sinea

struct DockPresenceTests {
    private func window(_ style: NSWindow.StyleMask = [.titled, .closable], panel: Bool = false) -> NSWindow {
        let type: NSWindow.Type = panel ? NSPanel.self : NSWindow.self
        let window = type.init(
            contentRect: NSRect(x: -9000, y: -9000, width: 100, height: 100), styleMask: style, backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        return window
    }

    @Test func showsInTheDockOnlyWhileATitledWindowIsOpen() {
        let titled = window()
        let panel = window(panel: true)
        let borderless = window(.borderless)
        panel.orderFrontRegardless()
        borderless.orderFrontRegardless()
        #expect(DockPresence.policy(for: [titled, panel, borderless]) == .accessory)
        titled.orderFrontRegardless()
        #expect(DockPresence.policy(for: [titled, panel, borderless]) == .regular)
        #expect(DockPresence.policy(for: [titled, panel, borderless], excluding: ObjectIdentifier(titled)) == .accessory)
        [titled, panel, borderless].forEach { $0.orderOut(nil) }
    }
}
