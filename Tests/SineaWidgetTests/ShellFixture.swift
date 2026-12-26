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
    let practice: PracticeStore
    let stats: StatsStore
    let personal: PersonalStore
    let permissions: PermissionCenter
    let data: DataStore
    let traces: Journal
    let sends: Journal
    let sent: SentHistory
    let phrases: Journal
    let hub = HubModel(defaults: MemoryDefaults())
    let gettingStarted = GettingStarted(defaults: MemoryDefaults())
    let onboarding = OnboardingModel(defaults: MemoryDefaults())
    let trackpad: TrackpadCheck
    let sandbox: TracingSandbox

    init(
        canPostEvents: Bool = false, askedBefore: Bool = false, trackpads: Int = 1, conflict: TrackpadConflict? = nil,
        assistant: AssistAvailability = .available, loginFails: Bool = false
    ) {
        activity = ActivityStore(directory: directory)
        practice = PracticeStore(directory: directory)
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
        sent = SentHistory(journal: sends)
        phrases = Journal(name: "phrases", directory: directory)
        let flows = Journal(name: "flows", directory: directory)
        sandbox = TracingSandbox(
            settings: settings, permissions: permissions, cleanUp: { text in text.prefix(1).uppercased() + text.dropFirst() + "." })
        data = DataStore(
            directory: directory, personal: personal, traces: traces, flows: flows, sends: sends, phrases: phrases, history: history,
            stats: stats, activity: activity, practice: practice)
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

    var hubActions = HubActions(userName: { "Léa Martin" })
    var license = LicenseCenter(configuration: nil)
    var updates = UpdateCenter(configuration: nil)
    var inboxSignals = InboxCenter.Signals()
    lazy var inbox = InboxCenter(fileURL: directory.appending(path: "inbox.json")) { [unowned self] in inboxSignals }

    var hubView: HubView {
        HubView(
            model: hub, settings: settings, activity: activity, practice: practice, personal: personal, permissions: permissions,
            history: history,
            sent: sent, hotKey: hotKey, data: data, license: license, gettingStarted: gettingStarted, updates: updates, inbox: inbox,
            actions: hubActions)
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
        settings.addSnippet(trigger: "addr", expansion: "12 rue des Lilas, 75011 Paris")
        settings.addSnippet(trigger: "sig", expansion: "Léa Martin\nProduct designer")
        settings.addSnippet(trigger: "brb", expansion: "Be right back")
        settings.addSnippet(trigger: "@me", expansion: "lea.martin@example.com")
        let records = (0..<148).map { index in
            PhraseRecord(
                language: .french, layout: .azerty, sentence: "phrase \(index)",
                strokes: [TimedStroke(points: [Point(0, 0), Point(1, 0)], times: [0, 14])])
        }
        hubActions.loadPractice = { PracticeProgress(total: 600, records: records) }
        fillPractice(now: .now)
        fillSends(today: today)
    }

    private func fillPractice(now: Date) {
        let attempts: [(Double, String, [String])] = [
            (-49, "je passe te prendre vers huit heures", ["je", "passe", "te", "prendre", "vers", "huit", "heures"]),
            (-26, "le train a encore du retard ce matin", ["le", "train", "a", "encore", "du", "retard", "ce", "matin"]),
            (-1.2, "il fait trop chaud pour sortir maintenant", ["il", "fait", "trop", "chaud", "pour", "sortir", "maintenant"]),
            (-1.1, "on se retrouve devant la gare", ["on", "se", "retrouve", "devant", "la", "gare"]),
            (-0.4, "tu peux m’envoyer le document avant midi", ["tu", "peux", "m'envoyer", "les", "document", "midi"]),
            (-0.3, "nous n'avons pas cours aujourd'hui", ["nous", "n'avons", "pas", "cours", "aujourd'hui"]),
            (-0.2, "je t'en prie, Mario", ["je", "tant", "prie", "mario"]),
            (-0.1, "j'essaierai de vous aider", ["j'essaierai", "de", "vous", "aider"]),
        ]
        for (hours, sentence, reading) in attempts {
            let seconds = Double(reading.count) * 0.9 + 1.5
            practice.record(
                PracticeVerdict(sentence: sentence, reading: reading, seconds: seconds).attempt(at: now.addingTimeInterval(hours * 3_600)))
        }
    }

    private func fillSends(today: Date) {
        let sent: [(Int, Int, Int, String, String?)] = [
            (0, 17, 42, "On se retrouve devant le cinéma à huit heures, je prends les places.", nil),
            (
                0, 15, 8, "Merci pour le retour, je corrige la maquette et je te renvoie le lien ce soir.",
                "merci pour le retour je corrige la maquette et je te renvoie le lien ce soir"
            ),
            (0, 11, 31, "Bonne idée, on garde la version courte pour la page d’accueil.", nil),
            (0, 9, 5, "Bonjour à tous, la réunion de demain est décalée à 10 h.", "bonjour a tous la reunion de demain est decalee a 10 h"),
            (1, 22, 14, "Je t’appelle demain matin, bonne nuit !", nil),
            (
                1, 18, 47,
                "Le ticket est prêt pour la revue. J’ai ajouté les captures avant et après, et une note sur le cas du clavier QWERTY.",
                "le ticket est pret pour la revue j ai ajoute les captures avant et apres et une note sur le cas du clavier qwerty"
            ),
            (1, 10, 2, "Parfait, à tout à l’heure.", nil),
            (4, 16, 20, "Voici l’adresse : 12 rue des Lilas, 75011 Paris.", nil),
            (4, 14, 55, "Est-ce que quelqu’un a les chiffres de novembre ?", "est ce que quelqu un a les chiffres de novembre"),
        ]
        for (daysAgo, hour, minute, text, original) in sent {
            guard
                let day = Calendar.current.date(byAdding: .day, value: -daysAgo, to: today),
                let date = Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: day)
            else { continue }
            sends.write(
                SentText(
                    startedAt: date.addingTimeInterval(-20), confirmedAt: date, insertedAt: date, original: original ?? text,
                    inserted: text, tracedWords: text.split(separator: " ").count, corrections: 0))
        }
    }

    var onboardingView: OnboardingView {
        OnboardingView(
            model: onboarding, settings: settings, hotKey: hotKey, permissions: permissions, trackpad: trackpad, sandbox: sandbox,
            actions: OnboardingActions())
    }
}
