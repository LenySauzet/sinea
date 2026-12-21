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
            directory: directory, personal: personal, traces: traces, flows: flows, sends: sends, phrases: phrases, history: history,
            stats: stats, activity: activity)
        hubActions.loadPractice = { PracticeProgress(total: 600, records: []) }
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

    var hubActions = HubActions()

    var hubView: HubView {
        HubView(model: hub, settings: settings, activity: activity, personal: personal, permissions: permissions, actions: hubActions)
    }

    func populateHub() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        for offset in 0..<150 {
            var mix = UInt64(offset) &* 0x9E37_79B9_7F4A_7C15
            mix ^= mix >> 29
            mix = mix &* 0xBF58_476D_1CE4_E5B9
            let roll = Int(mix % 100)
            guard offset == 0 || roll > 38 else { continue }
            let words = [40, 120, 260, 480, 900, 1_240][roll % 6]
            let traced = words * 9 / 10
            let corrected = offset < 30 ? traced * 6 / 100 : traced * 9 / 100
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today)?.addingTimeInterval(12 * 3_600) else { continue }
            activity.add(
                ActivityTotals(
                    words: words, tracedWords: traced, correctedWords: corrected, corrections: words / 8, sends: max(1, words / 25),
                    activeSeconds: Double(words) * 2),
                at: date)
        }
        let added = [
            ("Figma", 2), ("Kubernetes", 23), ("Montréal", 26), ("Notion", 31), ("PolyForm", 32), ("SwiftUI", 37), ("Tahoe", 39),
            ("trackpad", 41), ("Wispr", 42), ("Xcode", 43),
        ]
        for (word, daysAgo) in added {
            settings.addCustomWord(word, at: calendar.date(byAdding: .day, value: -daysAgo, to: today) ?? today)
        }
        let uses = ["figma": 41, "kubernetes": 12, "montréal": 9, "notion": 22, "polyform": 2, "swiftui": 64, "tahoe": 18, "trackpad": 87]
        let learned = ["bonjour": 140, "merci": 96, "réunion": 31, "demain": 27, "vraiment": 19, "projet": 12, "écrire": 7, "clavier": 5]
        for (word, count) in uses.merging(learned, uniquingKeysWith: +) {
            personal.learn(from: Array(repeating: word, count: count).joined(separator: " "))
        }
        settings.addTextShortcut(trigger: "addr", expansion: "12 rue des Lilas, 75011 Paris")
        settings.addTextShortcut(trigger: "sig", expansion: "Léa Martin\nProduct designer")
        settings.addTextShortcut(trigger: "brb", expansion: "Be right back")
        settings.addTextShortcut(trigger: "@me", expansion: "lea.martin@example.com")
        let records = (0..<148).map { index in
            PhraseRecord(
                language: .french, layout: .azerty, sentence: "phrase \(index)",
                strokes: [TimedStroke(points: [Point(0, 0), Point(1, 0)], times: [0, 14])])
        }
        hubActions.loadPractice = { PracticeProgress(total: 600, records: records) }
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
