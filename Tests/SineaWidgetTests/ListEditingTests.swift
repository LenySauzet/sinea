import AppKit
import SineaCore
import Testing

@testable import Sinea

@Suite(.serialized)
struct ListEditingTests {
    @Test(arguments: [HubSection.dictionary, .snippets]) func returnSavesAndClosesTheEditor(section: HubSection) async {
        let (fixture, window) = await open(section)
        let fields = textFields(in: window)
        fixture.hub.startAdding(in: section)
        try? await Task.sleep(for: .milliseconds(600))
        #expect(textFields(in: window) > fields)
        type(section == .snippets ? "zq\tZed" : "Zedword", in: window)
        press(36, "\r", in: window)
        try? await Task.sleep(for: .milliseconds(900))
        #expect(textFields(in: window) == fields)
        if section == .snippets {
            #expect(fixture.settings.snippets.contains { $0.trigger == "zq" })
        }
        window.orderOut(nil)
    }

    @Test(arguments: [HubSection.dictionary, .snippets]) func escapeClosesTheEditor(section: HubSection) async {
        let (fixture, window) = await open(section)
        let fields = textFields(in: window)
        fixture.hub.startAdding(in: section)
        try? await Task.sleep(for: .milliseconds(600))
        type("zq", in: window)
        press(53, "\u{1b}", in: window)
        try? await Task.sleep(for: .milliseconds(900))
        #expect(textFields(in: window) == fields)
        window.orderOut(nil)
    }

    private func open(_ section: HubSection) async -> (ShellFixture, NSWindow) {
        _ = NSApplication.shared
        let fixture = ShellFixture()
        fixture.populateHub()
        fixture.hub.section = section
        let window = HubWindow(model: fixture.hub) { fixture.hubView }.makeWindow()
        window.setContentSize(Metrics.Hub.idealSize)
        window.setFrameOrigin(NSPoint(x: -9000, y: -9000))
        window.orderFrontRegardless()
        window.makeKey()
        try? await Task.sleep(for: .milliseconds(600))
        return (fixture, window)
    }

    private func type(_ text: String, in window: NSWindow) {
        for character in text {
            let string = String(character)
            press(string == "\t" ? 48 : 0, string, in: window)
        }
    }

    private func press(_ keyCode: UInt16, _ characters: String, in window: NSWindow) {
        for type in [NSEvent.EventType.keyDown, .keyUp] {
            let event = NSEvent.keyEvent(
                with: type, location: .zero, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: window.windowNumber, context: nil, characters: characters, charactersIgnoringModifiers: characters,
                isARepeat: false, keyCode: keyCode)!
            window.sendEvent(event)
        }
    }

    private func textFields(in window: NSWindow) -> Int {
        func count(_ view: NSView) -> Int {
            (view is NSTextField && (view as! NSTextField).isEditable ? 1 : 0) + view.subviews.reduce(0) { $0 + count($1) }
        }
        return window.contentView.map(count) ?? 0
    }
}
