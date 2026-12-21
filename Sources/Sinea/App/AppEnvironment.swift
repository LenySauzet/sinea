import Foundation
import Observation

final class AppEnvironment {
    let settings = SettingsStore()
    let history = HistoryStore()
    let stats = StatsStore()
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
        overlay = OverlayController(
            settings: settings, decoders: decoders, personal: personal, history: history, stats: stats, traces: traces, sends: sends,
            phrases: phrases, flows: flows)
    }

    func start() {
        Task { await personal.load() }
        overlay.start()
        welcome.showIfNeeded(settings: settings)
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

    func flushWrites() {
        for journal in [traces, sends, phrases, flows] { journal.flush() }
        personal.flush()
    }

    private func observe<Value>(_ read: @escaping @MainActor @Sendable () -> Value, apply: @escaping @MainActor @Sendable (Value) -> Void) {
        apply(
            withObservationTracking(read) {
                Task { @MainActor in self.observe(read, apply: apply) }
            })
    }
}
