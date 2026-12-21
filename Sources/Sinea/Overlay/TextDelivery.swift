import AppKit
import SineaAssist
import SineaCore

final class TextDelivery {
    private static let pasteSettleDelay = Duration.milliseconds(250)

    private let overlay: OverlayModel
    private let panel: OverlayPanel
    private let settings: SettingsStore
    private let permissions: PermissionCenter
    private let history: HistoryStore
    private let sends: Journal
    private let inserter = TextInserter()
    private let reviser = Reviser()
    private var queue: Task<Void, Never>?

    init(
        overlay: OverlayModel, panel: OverlayPanel, settings: SettingsStore, permissions: PermissionCenter, history: HistoryStore,
        sends: Journal
    ) {
        self.overlay = overlay
        self.panel = panel
        self.settings = settings
        self.permissions = permissions
        self.history = history
        self.sends = sends
    }

    func prepare() {
        if settings.revisesText { reviser.prepare(vocabulary: settings.customWords) }
    }

    func send(_ text: String, allowsRevision: Bool, tally: SessionTally, confirmedAt: Date) {
        let revises =
            allowsRevision && settings.revisesText && permissions.check(.cleanUp).isGranted && !Tokenizer.words(in: text).isEmpty
        let previous = queue
        if revises { overlay.pendingRevisions += 1 }
        queue = Task { [weak self] in
            let revised = revises ? await self?.reviser.revise(text) : nil
            await previous?.value
            guard let self else { return }
            if revises { overlay.pendingRevisions -= 1 }
            let inserted = revised ?? text
            await insert(inserted + " ")
            if settings.learnsFromWriting {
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
        if inserter.insert(text, pastes: permissions.check(.pasting).isGranted) == .copiedOnly {
            overlay.post(Capability.pasting.fallbackNotice)
            permissions.request(.pasting)
        }
        guard holdsKey else { return }
        try? await Task.sleep(for: Self.pasteSettleDelay)
        if overlay.isOpen { panel.takeKey() }
    }
}
