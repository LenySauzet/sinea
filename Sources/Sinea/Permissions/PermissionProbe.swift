import AppKit
import ApplicationServices
import ServiceManagement
import SineaAssist
import SineaCore

struct PermissionProbe {
    var canPostEvents: () -> Bool
    var requestPostEvents: () -> Void
    var isAccessibilityTrusted: () -> Bool
    var requestAccessibilityTrust: () -> Void
    var trackpadCount: () -> Int?
    var assistant: () -> AssistAvailability
    var hasFlowModel: () -> Bool
    var hasPhrasePrompts: (Language) -> Bool
    var loginItemStatus: () -> SMAppService.Status
    var setLoginItem: (Bool) throws -> Void
    var open: (SystemSettingsPane) -> Void
    var operatingSystem: OperatingSystemVersion

    static let live = PermissionProbe(
        canPostEvents: { CGPreflightPostEventAccess() },
        requestPostEvents: { CGRequestPostEventAccess() },
        isAccessibilityTrusted: { AXIsProcessTrusted() },
        requestAccessibilityTrust: { AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary) },
        trackpadCount: { TrackpadSurface.deviceCount },
        assistant: { AssistAvailability.current },
        hasFlowModel: { DecoderStore.hasFlowModel },
        hasPhrasePrompts: { TypingSession.promptsURL(for: $0) != nil },
        loginItemStatus: { SMAppService.mainApp.status },
        setLoginItem: { enabled in
            if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        },
        open: { pane in
            if let url = pane.url {
                NSWorkspace.shared.open(url)
            } else {
                SMAppService.openSystemSettingsLoginItems()
            }
        },
        operatingSystem: ProcessInfo.processInfo.operatingSystemVersion
    )
}
