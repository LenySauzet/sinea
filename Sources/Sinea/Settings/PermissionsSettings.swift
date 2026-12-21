import SineaAssist
import SineaCore
import SwiftUI

struct PermissionsSettings: View {
    let settings: SettingsStore
    let permissions: PermissionCenter
    let notify: (String) -> Void
    @Environment(\.controlActiveState) private var activeState

    var body: some View {
        SettingsPane {
            SettingsGroup(permissions.accessibilityPaneName) {
                accessRow(.pasting, detail: "Pastes what you send into the app you’re using.")
                accessRow(.selectionImport, detail: "Brings in the text you selected, so you can rewrite it.")
                accessRow(.pointerControl, detail: "Keeps the pointer still while two fingers move the cursor.")
            } footer: {
                HStack {
                    Text("One switch in System Settings covers all three.")
                        .font(.system(size: 11.5))
                        .foregroundStyle(Palette.Ink.secondary)
                    Spacer()
                    Button("Open System Settings") { permissions.resolve(.pasting) }
                        .buttonStyle(.pill(.ghost, size: .small))
                }
            }
            SettingsGroup("Features") {
                trackpadRow
                appleIntelligenceRow
                wholeSentenceRow
                loginRow
            }
            SettingsGroup("Troubleshooting") {
                SettingsRow {
                    VStack(alignment: .leading, spacing: Space.s) {
                        SettingsLabel(
                            title: "Allowed, but Sinea still can’t type?",
                            detail: "This can happen after an update. In System Settings, remove Sinea from the list, then add it again.")
                        HStack(spacing: Space.s) {
                            Button("Copy App Path") {
                                NSPasteboard.general.replaceContents(with: Bundle.main.bundlePath)
                                notify("Path copied")
                            }
                            Button("Check Again", action: permissions.refresh)
                        }
                        .buttonStyle(.pill(.ghost, size: .small))
                    }
                } trailing: {
                    EmptyView()
                }
            }
        }
        .task(id: activeState == .key) {
            guard activeState == .key else { return }
            while !Task.isCancelled {
                permissions.refresh()
                try? await Task.sleep(for: PermissionCenter.watchInterval)
            }
        }
    }

    private func accessRow(_ capability: Capability, detail: String) -> some View {
        let isGranted = permissions.status(of: capability).isGranted
        return PermissionRow(title: capability.title, detail: detail, status: isGranted ? .success : .warning) {
            Text(isGranted ? "Allowed" : "Not allowed")
        }
    }

    private var trackpadRow: some View {
        let status = permissions.status(of: .trackpadContacts)
        let detail = status.reason ?? "Three-finger open, taps, resting fingers. No permission needed."
        return PermissionRow(title: "Trackpad gestures", detail: detail, status: status.isGranted ? .success : .neutral) {
            Text(status.isGranted ? "Working" : "Not available")
        }
    }

    @ViewBuilder
    private var appleIntelligenceRow: some View {
        switch permissions.assistant {
        case .available, .unknown:
            PermissionRow(title: "Apple Intelligence", detail: "Cleans up your text on this Mac before inserting.", status: .success) {
                Text("On")
            }
        case .turnedOff:
            PermissionRow(
                title: "Apple Intelligence", detail: "Turned off in System Settings. Text is inserted as you traced it.", status: .warning
            ) {
                Button("Turn On…") { permissions.open(.appleIntelligence) }
                    .buttonStyle(.pill(.ghost, size: .small))
            }
        case .modelNotReady:
            PermissionRow(
                title: "Apple Intelligence", detail: "Still getting ready. Text is inserted as you traced it.", status: .neutral
            ) {
                Text("Not ready")
            }
        case .deviceNotEligible:
            PermissionRow(title: "Apple Intelligence", detail: "Not available on this Mac.", status: .neutral) {
                Text("Not available")
            }
        }
    }

    private var wholeSentenceRow: some View {
        let detail: String
        let isAvailable: Bool
        if !DecoderStore.supportsFlow(language: settings.language, layout: settings.layout) {
            (detail, isAvailable) = ("Available in French with the AZERTY layout.", false)
        } else if !permissions.status(of: .wholeSentenceModel).isGranted {
            (detail, isAvailable) = ("Model not installed.", false)
        } else {
            (detail, isAvailable) = ("Trace a whole French sentence in one stroke.", true)
        }
        return PermissionRow(title: "Whole sentences in one stroke", detail: detail, status: isAvailable ? .success : .neutral) {
            Text(isAvailable ? "Available" : "Not available")
        }
    }

    @ViewBuilder
    private var loginRow: some View {
        switch permissions.status(of: .loginItem) {
        case .granted:
            PermissionRow(title: "Open at login", detail: "Sinea is ready as soon as you log in.", status: .success) {
                Text("Allowed")
            }
        case .denied(let reason):
            PermissionRow(title: "Open at login", detail: reason, status: .warning) {
                Button("Open…") { permissions.openSystemSettings(for: .loginItem) }
                    .buttonStyle(.pill(.ghost, size: .small))
            }
        case .notApplicable, .unknown:
            PermissionRow(title: "Open at login", detail: "Turned off in General.", status: .neutral) {
                Text("Off")
            }
        }
    }
}
