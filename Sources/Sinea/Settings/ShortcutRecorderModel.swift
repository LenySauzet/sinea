import AppKit
import Carbon.HIToolbox
import Observation

@Observable
final class ShortcutRecorderModel {
    private(set) var isRecording = false
    private(set) var heldModifiers: NSEvent.ModifierFlags = []
    private(set) var rejected: Shortcut?
    private(set) var conflict: ShortcutConflict?
    @ObservationIgnored private let settings: SettingsStore
    @ObservationIgnored private let hotKey: HotKey
    @ObservationIgnored private let reserved: () -> [Shortcut]
    @ObservationIgnored private var monitor: Any?

    init(settings: SettingsStore, hotKey: HotKey, reserved: @escaping () -> [Shortcut] = { ShortcutConflict.systemShortcuts }) {
        self.settings = settings
        self.hotKey = hotKey
        self.reserved = reserved
    }

    var problem: String? {
        if let rejected, let conflict { return conflict.message(for: rejected) }
        if hotKey.registrationFailed, let shortcut = settings.shortcut { return ShortcutConflict.taken.message(for: shortcut) }
        return nil
    }

    func start() {
        guard !isRecording else { return }
        isRecording = true
        heldModifiers = []
        hotKey.suspend()
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .flagsChanged, .leftMouseDown]) { [weak self] event in
            MainActor.assumeIsolated { self?.handle(event) ?? false } ? nil : event
        }
    }

    func stop() {
        guard isRecording else { return }
        isRecording = false
        heldModifiers = []
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        hotKey.resume()
    }

    func clear() {
        settings.shortcut = nil
        rejected = nil
        conflict = nil
        stop()
    }

    func press(keyCode: UInt16, modifiers: NSEvent.ModifierFlags, characters: String) {
        let modifiers = modifiers.intersection(Shortcut.relevantModifiers)
        switch Int(keyCode) {
        case kVK_Escape where modifiers.isEmpty:
            stop()
        case kVK_Delete where modifiers.isEmpty, kVK_ForwardDelete where modifiers.isEmpty:
            clear()
        default:
            let shortcut = Shortcut(keyCode: keyCode, modifiers: modifiers, character: characters)
            let found = shortcut == settings.shortcut ? nil : ShortcutConflict.find(for: shortcut, reserved: reserved())
            rejected = found == nil ? nil : shortcut
            conflict = found
            if found == nil { settings.shortcut = shortcut }
            stop()
        }
    }

    private func handle(_ event: NSEvent) -> Bool {
        switch event.type {
        case .keyDown:
            press(keyCode: event.keyCode, modifiers: event.modifierFlags, characters: event.charactersIgnoringModifiers ?? "")
            return true
        case .flagsChanged:
            heldModifiers = event.modifierFlags.intersection(Shortcut.relevantModifiers)
            return true
        default:
            stop()
            return false
        }
    }
}
