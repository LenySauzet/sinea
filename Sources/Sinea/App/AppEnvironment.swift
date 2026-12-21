import AppKit
import Observation
import SineaCore

final class AppEnvironment {
    let settings = SettingsStore()
    let history = HistoryStore()
    let activity = ActivityStore()
    let stats: StatsStore
    let permissions: PermissionCenter
    let data: DataStore
    let traces = Journal(name: "traces", capacity: 200_000_000)
    let sends = Journal(name: "sends")
    let phrases = Journal(name: "phrases", capacity: nil)
    let flows = Journal(name: "flows", capacity: 200_000_000)
    let overlay: OverlayController
    private let decoders = DecoderStore()
    private let personal = PersonalStore()
    let hotKey = HotKey()
    private let welcome = WelcomeWindow()

    init() {
        stats = StatsStore(activity: activity)
        permissions = PermissionCenter(settings: settings)
        overlay = OverlayController(
            settings: settings, permissions: permissions, decoders: decoders, personal: personal, history: history, stats: stats,
            traces: traces, sends: sends, phrases: phrases, flows: flows)
        data = DataStore(personal: personal, journals: [traces, flows, sends, phrases], history: history, stats: stats, activity: activity)
        overlay.menuItems = { [unowned self] openSettings in menuItems(openSettings: openSettings) }
    }

    func start() {
        Task { await personal.load() }
        Task { await activity.load() }
        permissions.startObserving()
        overlay.start()
        welcome.showIfNeeded(settings: settings, permissions: permissions)
        observe({ [settings, personal] in personal.familiarWords.union(settings.vocabulary) }) { [decoders] words in
            decoders.loadFlow(vocabulary: words)
        }
        observe({ [settings] in (settings.layout, settings.vocabulary) }) { [decoders] layout, words in
            decoders.load(layout: layout, customWords: words)
        }
        observe({ [settings] in settings.shortcut }) { [hotKey, overlay] shortcut in
            hotKey.register(shortcut) { overlay.toggle() }
        }
        observe({ [settings] in settings.showsPill }) { [overlay] _ in
            overlay.applyPillVisibility()
        }
        observe({ [settings] in settings.opensWithSwipe }) { [overlay] _ in
            overlay.applyTrackpadReading()
        }
    }

    func showWelcome() {
        welcome.show(settings: settings, permissions: permissions)
    }

    func menuItems(openSettings: @escaping () -> Void) -> [MenuItem] {
        let state = AppMenu.State(
            isWidgetOpen: overlay.isOpen,
            shortcut: settings.shortcut,
            recentTexts: history.entries,
            isRecordingPhrases: overlay.isRecordingPhrases,
            hasRecordings: overlay.hasRecordings,
            attention: permissions.attention,
            hotKeyFailed: hotKey.registrationFailed,
            wordsToday: activity.today.words
        )
        let actions = AppMenu.Actions(
            toggleWidget: { [overlay] in overlay.toggle() },
            fix: { [permissions] capability in
                capability.pane == nil ? openSettings() : permissions.resolve(capability)
            },
            reinsert: { [overlay] text in overlay.reinsert(text) },
            clearHistory: { [data] in data.erase([.history]) },
            toggleRecordingPhrases: { [overlay] in overlay.toggleRecordingPhrases() },
            exportRecordings: { [overlay] in overlay.exportRecordings() },
            openSettings: openSettings,
            showWelcome: { [unowned self] in showWelcome() },
            quit: { NSApp.terminate(nil) }
        )
        return AppMenu(state: state, actions: actions).items
    }

    func flushWrites() {
        for journal in [traces, sends, phrases, flows] { journal.flush() }
        personal.flush()
        activity.flush()
    }

    private func observe<Value>(_ read: @escaping @MainActor @Sendable () -> Value, apply: @escaping @MainActor @Sendable (Value) -> Void) {
        apply(
            withObservationTracking(read) {
                Task { @MainActor in self.observe(read, apply: apply) }
            })
    }
}
