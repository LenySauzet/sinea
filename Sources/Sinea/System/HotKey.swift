import AppKit
import Carbon.HIToolbox
import Observation

@Observable
final class HotKey {
    private static let signature: OSType = 0x5349_4E45

    private(set) var registrationFailed = false
    @ObservationIgnored private var isSuspended = false
    @ObservationIgnored private var shortcut: Shortcut?
    @ObservationIgnored private var hotKeyReference: EventHotKeyRef?
    @ObservationIgnored private var handlerReference: EventHandlerRef?
    @ObservationIgnored private var action: () -> Void = {}

    isolated deinit {
        unregister()
        if let handlerReference { RemoveEventHandler(handlerReference) }
    }

    func register(_ shortcut: Shortcut?, action: @escaping () -> Void) {
        unregister()
        self.shortcut = shortcut
        self.action = action
        guard let shortcut, !isSuspended else {
            registrationFailed = false
            return
        }
        installHandlerIfNeeded()
        let status = RegisterEventHotKey(
            UInt32(shortcut.keyCode),
            shortcut.carbonModifiers,
            EventHotKeyID(signature: Self.signature, id: 1),
            GetEventDispatcherTarget(),
            0,
            &hotKeyReference
        )
        registrationFailed = status != noErr
    }

    func suspend() {
        isSuspended = true
        unregister()
    }

    func resume() {
        isSuspended = false
        register(shortcut, action: action)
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
