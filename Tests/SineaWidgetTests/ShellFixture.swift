import AppKit
import Foundation
import ServiceManagement
import SineaAssist
import SineaCore

@testable import Sinea

final class ShellFixture {
    let directory = FileManager.default.temporaryDirectory.appending(path: "sinea-shell-\(UUID().uuidString)")
    let settings = SettingsStore(defaults: MemoryDefaults())
    let history = HistoryStore(defaults: MemoryDefaults())
    let hotKey = HotKey()
    let activity: ActivityStore
    let stats: StatsStore
    let personal: PersonalStore
    let permissions: PermissionCenter
    let data: DataStore
    let hub = HubModel(defaults: MemoryDefaults())
    let onboarding = OnboardingModel(defaults: MemoryDefaults())
    let trackpad: TrackpadCheck
    let sandbox: TracingSandbox

    init(canPostEvents: Bool = false, askedBefore: Bool = false, trackpads: Int = 1, conflict: TrackpadConflict? = nil) {
        activity = ActivityStore(directory: directory)
        stats = StatsStore(activity: activity, defaults: MemoryDefaults())
        personal = PersonalStore(directory: directory)
        let probe = PermissionProbe(
            canPostEvents: { canPostEvents },
            requestPostEvents: {},
            isAccessibilityTrusted: { canPostEvents },
            requestAccessibilityTrust: {},
            trackpadCount: { trackpads },
            assistant: { .available },
            hasFlowModel: { true },
            hasPhrasePrompts: { $0 == .french },
            loginItemStatus: { .enabled },
            setLoginItem: { _ in },
            open: { _ in },
            operatingSystem: OperatingSystemVersion(majorVersion: 27, minorVersion: 3, patchVersion: 0)
        )
        let permissionDefaults = MemoryDefaults()
        if askedBefore { permissionDefaults.set([Capability.pasting.rawValue], forKey: "askedCapabilities") }
        permissions = PermissionCenter(settings: settings, probe: probe, defaults: permissionDefaults)
        trackpad = TrackpadCheck { conflict }
        let journal = Journal(name: "traces", directory: directory)
        sandbox = TracingSandbox(
            settings: settings, permissions: permissions, decoders: DecoderStore(), personal: personal, stats: stats, traces: journal,
            phrases: journal, flows: journal, cleanUp: { text in text.prefix(1).uppercased() + text.dropFirst() + "." })
        sandbox.hasPlayedGhost = true
        data = DataStore(
            directory: directory, personal: personal, journals: [Journal(name: "traces", directory: directory)], history: history,
            stats: stats, activity: activity)
    }

    var hubView: HubView {
        HubView(
            model: hub, settings: settings, activity: activity, stats: stats, personal: personal, permissions: permissions,
            actions: HubActions())
    }

    var settingsView: SettingsView {
        SettingsView(
            settings: settings, history: history, hotKey: hotKey, permissions: permissions, data: data, showWelcome: {}, openHub: { _ in })
    }

    var onboardingView: OnboardingView {
        OnboardingView(
            model: onboarding, settings: settings, permissions: permissions, trackpad: trackpad, sandbox: sandbox,
            actions: OnboardingActions())
    }
}
