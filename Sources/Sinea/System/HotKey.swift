import AppKit
import Carbon.HIToolbox
import Observation

@Observable
final class HotKey {
    private static let signature: OSType = 0x5349_4E45

    private(set) var registrationFailed = false
    @ObservationIgnored private var hotKeyReference: EventHotKeyRef?
    @ObservationIgnored private var handlerReference: EventHandlerRef?
    @ObservationIgnored private var action: () -> Void = {}

    isolated deinit {
        unregister()
        if let handlerReference { RemoveEventHandler(handlerReference) }
    }

    func register(_ shortcut: Shortcut, action: @escaping () -> Void) {
        unregister()
        self.action = action
        installHandlerIfNeeded()
        let status = RegisterEventHotKey(
            UInt32(kVK_Space),
            shortcut.carbonModifiers,
            EventHotKeyID(signature: Self.signature, id: 1),
            GetEventDispatcherTarget(),
            0,
            &hotKeyReference
        )
        registrationFailed = status != noErr
    }

    private func unregister() {
        if let hotKeyReference { UnregisterEventHotKey(hotKeyReference) }
        hotKeyReference = nil
    }

    private func installHandlerIfNeeded() {
        guard handlerReference == nil else { return }
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(
            GetEventDispatcherTarget(),
            { _, _, context in
                guard let context else { return OSStatus(eventNotHandledErr) }
                let hotKey = Unmanaged<HotKey>.fromOpaque(context).takeUnretainedValue()
                MainActor.assumeIsolated { hotKey.action() }
                return noErr
            }, 1, &eventType, Unmanaged.passUnretained(self).toOpaque(), &handlerReference)
    }
}

private extension Shortcut {
    var carbonModifiers: UInt32 {
        var result = 0
        if modifiers.contains(.command) { result |= cmdKey }
        if modifiers.contains(.option) { result |= optionKey }
        if modifiers.contains(.control) { result |= controlKey }
        if modifiers.contains(.shift) { result |= shiftKey }
        return UInt32(result)
    }
}
