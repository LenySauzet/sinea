import SwiftUI

struct PermissionsStep: View {
    private static let appleIntelligenceSettings = URL(string: "x-apple.systempreferences:com.apple.Siri-Settings.extension")!

    let model: OnboardingModel
    @Bindable var settings: SettingsStore
    let permissions: PermissionCenter
    let trackpad: TrackpadCheck
    @Environment(\.appearsActive) private var appearsActive

    private var isGranted: Bool {
        permissions.status(of: .pasting).isGranted
    }

    private var state: PermissionState {
        PermissionState(of: .pasting, in: permissions)
    }

    private var warnsBeforeGranting: Bool {
        let system = permissions.operatingSystem
        return (system.majorVersion, system.minorVersion) >= (27, 3)
    }

    var body: some View {
        VStack(spacing: Space.m) {
            PermissionCard(
                capability: .pasting, symbol: "keyboard.badge.ellipsis",
                purpose:
                    "Sinea pastes what you send into the app you’re using. It also reads the selected text when you open it, and keeps the pointer still while you move the cursor.",
                permissions: permissions
            )
            if state == .stillDenied {
                Text("Already in the list? Remove Sinea with −, then add it again with + and the copied path.")
                    .textRole(.caption)
                    .foregroundStyle(Palette.Ink.tertiary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            checks
            if warnsBeforeGranting, state == .notAllowed {
                Text("macOS will show a warning before you can turn Sinea on. It’s the standard notice for any app that types for you.")
                    .textRole(.caption)
                    .foregroundStyle(Palette.Ink.tertiary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Space.l)
            }
        }
        .onChange(of: isGranted, initial: true) { wasGranted, granted in
            model.isContinueBlocked = !granted
            if granted, !wasGranted, appearsActive { Haptics { settings.playsHaptics }.play(.structure) }
        }
        .task(id: appearsActive) {
            guard appearsActive else { return }
            permissions.refresh()
            while !Task.isCancelled, !permissions.status(of: .pasting).isGranted {
                try? await Task.sleep(for: Motion.pollInterval)
                permissions.check(.pasting)
                permissions.check(.cleanUp)
            }
        }
    }

    private var checks: some View {
        VStack(spacing: 0) {
            trackpadRow
            cleanUpRow
        }
        .padding(.vertical, Space.xs)
        .background(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).fill(Palette.Surface.card))
    }

    private var trackpadRow: some View {
        let status = permissions.status(of: .trackpadContacts)
        return Group {
            switch status {
            case .notApplicable:
                CheckRow(title: "Trackpad gestures", detail: "No trackpad connected", status: .neutral) {}
            case .denied:
                CheckRow(title: "Trackpad gestures", detail: "Not available on this macOS", status: .warning) {}
            case .granted, .unknown:
                if trackpad.hasReadContact {
                    CheckRow(title: "Trackpad gestures", detail: "No permission needed", status: .success) {}
                } else {
                    CheckRow(title: "Trackpad gestures", detail: "Checking…", status: .checking) {}
                }
            }
        }
    }

    @ViewBuilder
    private var cleanUpRow: some View {
        let status = permissions.status(of: .cleanUp)
        if case .notApplicable = status {
            CheckRow(title: "Apple Intelligence cleanup", detail: "Not available on this Mac", status: .neutral) {}
        } else if status.isGranted, settings.revisesText {
            CheckRow(title: "Apple Intelligence cleanup", detail: "On, runs on this Mac", status: .success) {}
        } else {
            CheckRow(title: "Apple Intelligence cleanup", detail: "Off · Text will be inserted as you traced it", status: .neutral) {
                if status.isGranted {
                    Button("Turn On") { settings.revisesText = true }
                        .buttonStyle(.secondaryCapsule)
                } else {
                    Button("Turn On…") {
                        settings.revisesText = true
                        NSWorkspace.shared.open(Self.appleIntelligenceSettings)
                    }
                    .buttonStyle(.secondaryCapsule)
                }
            }
        }
    }
}
