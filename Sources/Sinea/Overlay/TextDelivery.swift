import AppKit
import SineaAssist
import SineaCore

final class TextDelivery {
    private static let minimumWordsToRevise = 3
    private static let pasteSettleDelay = Duration.milliseconds(250)
    private static let noticeDuration = Duration.seconds(4)

    private let overlay: OverlayModel
    private let panel: OverlayPanel
    private let settings: SettingsStore
    private let history: HistoryStore
    private let sends: Journal
    private let inserter = TextInserter()
    private let reviser = Reviser()
    private var queue: Task<Void, Never>?

    init(overlay: OverlayModel, panel: OverlayPanel, settings: SettingsStore, history: HistoryStore, sends: Journal) {
        self.overlay = overlay
        self.panel = panel
        self.settings = settings
        self.history = history
        self.sends = sends
    }

    func prepare() {
        if settings.revisesText { reviser.prepare(vocabulary: settings.customWords) }
    }

    func send(_ text: String, readings: [SwipedWord], allowsRevision: Bool, tally: SessionTally, confirmedAt: Date) {
        let revises =
            allowsRevision && settings.revisesText && Reviser.isAvailable && Tokenizer.words(in: text).count >= Self.minimumWordsToRevise
        let previous = queue
        if revises { overlay.pendingRevisions += 1 }
        queue = Task { [weak self] in
            let revised = revises ? await self?.reviser.revise(text, readings: readings) : nil
            await previous?.value
            guard let self else { return }
            if revises { overlay.pendingRevisions -= 1 }
            let inserted = revised ?? text
            await insert(inserted + " ")
            if settings.recordsTraces {
                sends.write(
                    SentText(
                        startedAt: tally.startedAt, confirmedAt: confirmedAt, insertedAt: .now, original: text, inserted: inserted,
                        tracedWords: tally.tracedWords, corrections: tally.corrections))
            }
        }
    }

    func insert(_ text: String) async {
        history.record(text.trimmingCharacters(in: .whitespaces))
        let holdsKey = overlay.isOpen
        if holdsKey { panel.lendKey() }
        if inserter.insert(text) == .copiedOnly {
            show(notice: "Copied · allow Sinea in Accessibility to paste")
            TextInserter.requestAccess()
        }
        guard holdsKey else { return }
        try? await Task.sleep(for: Self.pasteSettleDelay)
        if overlay.isOpen { panel.takeKey() }
    }

    private func show(notice: String) {
        overlay.notice = notice
        Task { [weak self] in
            try? await Task.sleep(for: Self.noticeDuration)
            guard self?.overlay.notice == notice else { return }
            self?.overlay.notice = nil
        }
    }
}
