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
    let traces: Journal
    let sends: Journal
    let phrases: Journal
    let hub = HubModel(defaults: MemoryDefaults())
    let onboarding = OnboardingModel(defaults: MemoryDefaults())
    let trackpad: TrackpadCheck
    let sandbox: TracingSandbox

    init(
        canPostEvents: Bool = false, askedBefore: Bool = false, trackpads: Int = 1, conflict: TrackpadConflict? = nil,
        assistant: AssistAvailability = .available, loginFails: Bool = false
    ) {
        activity = ActivityStore(directory: directory)
        stats = StatsStore(activity: activity, defaults: MemoryDefaults())
        personal = PersonalStore(directory: directory)
        let probe = PermissionProbe(
            canPostEvents: { canPostEvents },
            requestPostEvents: {},
            isAccessibilityTrusted: { canPostEvents },
            requestAccessibilityTrust: {},
            trackpadCount: { trackpads },
            assistant: { assistant },
            hasFlowModel: { true },
            hasPhrasePrompts: { $0 == .french },
            loginItemStatus: { .enabled },
            setLoginItem: { _ in if loginFails { throw CocoaError(.featureUnsupported) } },
            open: { _ in },
            operatingSystem: OperatingSystemVersion(majorVersion: 27, minorVersion: 3, patchVersion: 0)
        )
        let permissionDefaults = MemoryDefaults()
        if askedBefore { permissionDefaults.set([Capability.pasting.rawValue], forKey: "askedCapabilities") }
        permissions = PermissionCenter(settings: settings, probe: probe, defaults: permissionDefaults)
        trackpad = TrackpadCheck { conflict }
        traces = Journal(name: "traces", directory: directory)
        sends = Journal(name: "sends", directory: directory)
        phrases = Journal(name: "phrases", directory: directory)
        let flows = Journal(name: "flows", directory: directory)
        sandbox = TracingSandbox(
            settings: settings, permissions: permissions, decoders: DecoderStore(), personal: personal, stats: stats, traces: traces,
            phrases: phrases, flows: flows, cleanUp: { text in text.prefix(1).uppercased() + text.dropFirst() + "." })
        sandbox.hasPlayedGhost = true
        data = DataStore(
            directory: directory, personal: personal, traces: traces, flows: flows, sends: sends,
            phrases: phrases, history: history, stats: stats, activity: activity)
    }

    func fillData() async {
        await personal.load()
        await activity.load()
        let words = "bonjour salut merci demain toujours"
        personal.learn(from: words + " " + words)
        for _ in 0..<3 { history.record("Bonjour, à demain") }
        for _ in 0..<300 { traces.write(["word": String(repeating: "bonjour ", count: 80)]) }
        for _ in 0..<30 { sends.write(["original": String(repeating: "salut ", count: 60)]) }
        for _ in 0..<148 { phrases.write(["sentence": "Il fait beau"]) }
        stats.noteTracedWord()
        data.flush()
    }

    var hubView: HubView {
        HubView(
            model: hub, settings: settings, activity: activity, stats: stats, personal: personal, permissions: permissions,
            actions: HubActions())
    }

    var settingsView: SettingsView {
        SettingsView(
            settings: settings, history: history, hotKey: hotKey, permissions: permissions, data: data, showWelcome: {}, openHub: { _ in },
            notify: { _ in }, eraseEverything: {})
    }

    var onboardingView: OnboardingView {
        OnboardingView(
            model: onboarding, settings: settings, hotKey: hotKey, permissions: permissions, trackpad: trackpad, sandbox: sandbox,
            actions: OnboardingActions())
    }
}
