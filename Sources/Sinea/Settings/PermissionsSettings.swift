import SineaAssist
import SineaCore
import SwiftUI

struct PermissionsSettings: View {
    let settings: SettingsStore
    let permissions: PermissionCenter
    let notify: (String) -> Void
    @Environment(\.controlActiveState) private var activeState

    var body: some View {
        Form {
            Section {
                accessRow(.pasting, detail: "Pastes what you send into the app you’re using.")
                accessRow(.selectionImport, detail: "Brings in the text you selected, so you can rewrite it.")
                accessRow(.pointerControl, detail: "Keeps the pointer still while two fingers move the cursor.")
            } header: {
                Text(permissions.accessibilityPaneName)
            } footer: {
                HStack {
                    Text("One switch in System Settings covers all three.")
                    Spacer()
                    Button("Open System Settings") { permissions.resolve(.pasting) }
                        .controlSize(.small)
                }
            }
            Section("Features") {
                trackpadRow
                appleIntelligenceRow
                wholeSentenceRow
                loginRow
            }
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Allowed, but Sinea still can’t type?")
                    Text("This can happen after an update. In System Settings, remove Sinea from the list, then add it again.")
                        .font(.system(size: 11))
                        .foregroundStyle(Palette.Ink.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack {
                        Button("Copy App Path") {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(Bundle.main.bundlePath, forType: .string)
                            notify("Path copied")
                        }
                        Button("Check Again", action: permissions.refresh)
                    }
                    .controlSize(.small)
                    .padding(.top, 2)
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
            Text(isGranted ? "Allowed" : "Not allowed").foregroundStyle(Palette.Ink.secondary)
        }
    }

    private var trackpadRow: some View {
        let status = permissions.status(of: .trackpadContacts)
        let detail = status.reason ?? "Three-finger open, taps, resting fingers. No permission needed."
        return PermissionRow(title: "Trackpad gestures", detail: detail, status: status.isGranted ? .success : .neutral) {
            Text(status.isGranted ? "Working" : "Not available").foregroundStyle(Palette.Ink.secondary)
        }
    }

    @ViewBuilder
    private var appleIntelligenceRow: some View {
        switch permissions.assistant {
        case .available, .unknown:
            PermissionRow(title: "Apple Intelligence", detail: "Cleans up your text on this Mac before inserting.", status: .success) {
                Text("On").foregroundStyle(Palette.Ink.secondary)
            }
        case .turnedOff:
            PermissionRow(
                title: "Apple Intelligence", detail: "Turned off in System Settings. Text is inserted as you traced it.", status: .warning
            ) {
                Button("Turn On…") { permissions.open(.appleIntelligence) }
            }
        case .modelNotReady:
            PermissionRow(
                title: "Apple Intelligence", detail: "Still getting ready. Text is inserted as you traced it.", status: .neutral
            ) {
                Text("Not ready").foregroundStyle(Palette.Ink.secondary)
            }
        case .deviceNotEligible:
            PermissionRow(title: "Apple Intelligence", detail: "Not available on this Mac.", status: .neutral) {
                Text("Not available").foregroundStyle(Palette.Ink.secondary)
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
            Text(isAvailable ? "Available" : "Not available").foregroundStyle(Palette.Ink.secondary)
        }
    }

    @ViewBuilder
    private var loginRow: some View {
        switch permissions.status(of: .loginItem) {
        case .granted:
            PermissionRow(title: "Open at login", detail: "Sinea is ready as soon as you log in.", status: .success) {
                Text("Allowed").foregroundStyle(Palette.Ink.secondary)
            }
        case .denied(let reason):
            PermissionRow(title: "Open at login", detail: reason, status: .warning) {
                Button("Open…") { permissions.openSystemSettings(for: .loginItem) }
            }
        case .notApplicable, .unknown:
            PermissionRow(title: "Open at login", detail: "Turned off in General.", status: .neutral) {
                Text("Off").foregroundStyle(Palette.Ink.secondary)
            }
        }
    }
}
