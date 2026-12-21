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

    init(canPostEvents: Bool = false) {
        activity = ActivityStore(directory: directory)
        stats = StatsStore(activity: activity, defaults: MemoryDefaults())
        personal = PersonalStore(directory: directory)
        let probe = PermissionProbe(
            canPostEvents: { canPostEvents },
            requestPostEvents: {},
            isAccessibilityTrusted: { canPostEvents },
            requestAccessibilityTrust: {},
            trackpadCount: { 1 },
            assistant: { .available },
            hasFlowModel: { true },
            hasPhrasePrompts: { $0 == .french },
            loginItemStatus: { .enabled },
            setLoginItem: { _ in },
            open: { _ in },
            operatingSystem: OperatingSystemVersion(majorVersion: 27, minorVersion: 3, patchVersion: 0)
        )
        permissions = PermissionCenter(settings: settings, probe: probe, defaults: MemoryDefaults())
        hubActions.loadPractice = { PracticeProgress(total: 600, records: []) }
        data = DataStore(
            directory: directory, personal: personal, journals: [Journal(name: "traces", directory: directory)], history: history,
            stats: stats, activity: activity)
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
            settings: settings, history: history, hotKey: hotKey, permissions: permissions, data: data, showWelcome: {}, openHub: { _ in })
    }

    var onboardingView: OnboardingView {
        OnboardingView(model: onboarding, settings: settings, permissions: permissions, actions: OnboardingActions())
    }
}
