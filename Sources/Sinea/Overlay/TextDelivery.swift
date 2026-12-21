import AppKit
import SineaAssist
import SineaCore

final class TextDelivery {
    private static let pasteSettleDelay = Duration.milliseconds(250)
    private static let cleanupLimit = Duration.seconds(4)

    private let overlay: OverlayModel
    private let panel: OverlayPanel
    private let settings: SettingsStore
    private let permissions: PermissionCenter
    private let history: HistoryStore
    private let sends: Journal
    private let inserter = TextInserter()
    private let reviser = Reviser()
    private var queue: Task<Void, Never>?
    private var hasCopiedInstead = false
    private var hasSentWithoutCleanup = false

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
        let wantsCleanup = allowsRevision && settings.revisesText && !Tokenizer.words(in: text).isEmpty
        let revises = wantsCleanup && permissions.check(.cleanUp).isGranted
        if wantsCleanup, !revises, !hasSentWithoutCleanup {
            hasSentWithoutCleanup = true
            overlay.post("Sent as traced · cleanup is off", opening: .settings(.writing))
        }
        let previous = queue
        if revises { overlay.pendingRevisions += 1 }
        queue = Task { [weak self] in
            let started = ContinuousClock.now
            let revised = revises ? await self?.reviser.revise(text, within: Self.cleanupLimit) : nil
            let timedOut = revises && revised == nil && started.duration(to: .now) >= Self.cleanupLimit
            await previous?.value
            guard let self else { return }
            if revises { overlay.pendingRevisions -= 1 }
            if timedOut { overlay.post("Sent as traced · cleanup took too long") }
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
        if settings.learnsFromWriting { history.record(text.trimmingCharacters(in: .whitespaces)) }
        let holdsKey = overlay.isOpen
        if holdsKey { panel.lendKey() }
        if inserter.insert(text, pastes: permissions.check(.pasting).isGranted) == .copiedOnly {
            if hasCopiedInstead {
                overlay.post("Copied · click to let Sinea type", opening: .settings(.permissions))
            } else {
                hasCopiedInstead = true
                overlay.post("Copied · press ⌘ V to paste")
            }
            permissions.request(.pasting)
        }
        guard holdsKey else { return }
        try? await Task.sleep(for: Self.pasteSettleDelay)
        if overlay.isOpen { panel.takeKey() }
    }
}
