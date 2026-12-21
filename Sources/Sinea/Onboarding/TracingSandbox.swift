import AppKit
import Observation
import SineaAssist
import SineaCore

@Observable
final class TracingSandbox {
    private static let departureDuration = Duration.milliseconds(650)
    private static let ghostDelay = Duration.milliseconds(700)
    private static let ghostTick = Duration.milliseconds(16)
    private static let ghostPointsPerSecond = 60.0
    private static let ghostFade = Duration.milliseconds(450)

    let typing: TypingState
    var draftHeight = Metrics.draftMinimumHeight
    private(set) var traced: String?
    private(set) var result: FirstSentence?
    private(set) var departure: Departure?
    private(set) var ghost: Point?
    var hasPlayedGhost = false

    @ObservationIgnored var onSend: (FirstSentence) -> Void = { _ in }
    @ObservationIgnored private let session: TypingSession
    @ObservationIgnored private let settings: SettingsStore
    @ObservationIgnored private let permissions: PermissionCenter
    @ObservationIgnored private let stats: StatsStore
    @ObservationIgnored private let haptics: Haptics
    @ObservationIgnored private let reviser = Reviser()
    @ObservationIgnored private let cleanUp: ((String) async -> String?)?
    @ObservationIgnored private var taps = MultitouchTapRecognizer()
    @ObservationIgnored private var swipe = SwipeTracker()
    @ObservationIgnored private var fingerCount = 0
    @ObservationIgnored private var hasRecognisedWord = false
    @ObservationIgnored private var monitor: Any?

    init(
        settings: SettingsStore, permissions: PermissionCenter, decoders: DecoderStore, personal: PersonalStore, stats: StatsStore,
        traces: Journal, phrases: Journal, flows: Journal, cleanUp: ((String) async -> String?)? = nil
    ) {
        self.cleanUp = cleanUp
        self.settings = settings
        self.permissions = permissions
        self.stats = stats
        typing = TypingState(layout: .make(settings.layout))
        session = TypingSession(
            state: typing, decoders: decoders, personal: personal, settings: settings, stats: stats, traces: traces, phrases: phrases,
            flows: flows)
        haptics = Haptics { [settings] in settings.playsHaptics }
    }

    var prompt: String {
        settings.language == .french ? "ça me va très bien" : "sounds good to me"
    }

    func activate() {
        if typing.layout.id != settings.layout { typing.layout = .make(settings.layout) }
        if settings.revisesText { reviser.prepare(vocabulary: settings.customWords) }
        session.refresh()
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.scrollWheel, .rightMouseDown]) { [weak self] event in
            MainActor.assumeIsolated { self?.intercept(event) ?? false } ? nil : event
        }
    }

    func deactivate() {
        monitor.map(NSEvent.removeMonitor)
        monitor = nil
        session.reset()
        stats.abandonSession()
    }

    func handle(_ input: KeyboardInput) {
        if case .pressed = input { ghost = nil }
        session.handle(input)
        noteRecognition()
    }

    func receive(_ frame: TrackpadFrame) {
        fingerCount = frame.fingers.count
        if let fingers = taps.track(fingers: frame.fingers, at: frame.time) { session.handleTap(fingers: fingers) }
        session.handleTrackpadContact(fingerCount: frame.fingers.count)
        noteRecognition()
    }

    func tryAgain() {
        traced = nil
        result = nil
        session.reset()
        typing.draft = Draft()
        stats.abandonSession()
        session.refresh()
    }

    func send() {
        if let landing = session.landingFlow {
            Task { [weak self] in
                await landing.value
                self?.send()
            }
            return
        }
        session.completeWord()
        let text = typing.draft.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        session.confirmFlows(in: text)
        let words = Tokenizer.words(in: text).count
        let tally = stats.finishSession(words: words)
        let confirmedAt = Date.now
        depart(text)
        typing.draft = Draft()
        session.reset()
        session.refresh()
        haptics.play(.structure)
        traced = text
        result = nil
        let cleansUp = settings.revisesText && permissions.check(.cleanUp).isGranted
        Task { [weak self] in
            let cleaned = cleansUp ? await self?.clean(text) : nil
            guard let self, traced == text else { return }
            let sentence = FirstSentence(
                traced: text, sent: cleaned ?? text, isCleaned: cleaned != nil,
                duration: confirmedAt.timeIntervalSince(tally.startedAt ?? confirmedAt), words: words,
                rightFirstTime: max(words - tally.corrections, 0), date: confirmedAt)
            result = sentence
            onSend(sentence)
        }
    }

    func playGhost() async {
        guard !hasPlayedGhost else { return }
        hasPlayedGhost = true
        guard let word = prompt.split(separator: " ").first.map(String.init) else { return }
        let points = typing.layout.trace(for: word)
        guard points.count > 1 else { return }
        try? await Task.sleep(for: Self.ghostDelay)
        guard !session.isTracing, typing.draft.isBlank else { return }
        typing.trail = Trail(startingAt: points[0])
        ghost = points[0]
        let start = ContinuousClock.now
        var shown = 1
        while shown < points.count {
            try? await Task.sleep(for: Self.ghostTick)
            guard ghost != nil, !session.isTracing, !Task.isCancelled else { return }
            let due = min(Int((ContinuousClock.now - start) / .seconds(1) * Self.ghostPointsPerSecond) + 1, points.count)
            for point in points[shown..<max(due, shown)] { typing.trail?.extend(to: point) }
            shown = max(due, shown)
            ghost = points[shown - 1]
            typing.contactKeyID = typing.layout.key(at: points[shown - 1])?.id
        }
        let ending = Trail.Ending(isAccepted: true, date: .now)
        typing.trail?.ending = ending
        ghost = nil
        typing.contactKeyID = nil
        try? await Task.sleep(for: Self.ghostFade)
        if typing.trail?.ending == ending { typing.trail = nil }
    }

    private func clean(_ text: String) async -> String? {
        if let cleanUp { return await cleanUp(text) }
        return await reviser.revise(text)
    }

    private func noteRecognition() {
        guard !hasRecognisedWord, !typing.draft.isBlank else { return }
        hasRecognisedWord = true
        haptics.play(.structure)
    }

    private func depart(_ text: String) {
        let departure = Departure(text: text)
        self.departure = departure
        Task { [weak self] in
            try? await Task.sleep(for: Self.departureDuration)
            if self?.departure == departure { self?.departure = nil }
        }
    }

    private func intercept(_ event: NSEvent) -> Bool {
        guard event.window?.identifier == OnboardingWindow.identifier else { return false }
        switch event.type {
        case .rightMouseDown:
            if fingerCount >= 2 {
                session.clickWithTwoFingers()
            } else {
                session.handle(.secondaryClick)
            }
            return true
        case .scrollWheel where event.hasPreciseScrollingDeltas:
            handleSwipe(event)
            return true
        default:
            return false
        }
    }

    private func handleSwipe(_ event: NSEvent) {
        guard event.momentumPhase.isEmpty, !session.isTracing else { return }
        if event.phase == .began { swipe.begin() }
        guard event.phase == .began || event.phase == .changed else { return }
        let inverted = event.isDirectionInvertedFromDevice
        let upward = inverted ? -event.scrollingDeltaY : event.scrollingDeltaY
        let rightward = inverted ? event.scrollingDeltaX : -event.scrollingDeltaX
        switch swipe.track(rightward: Double(rightward), upward: Double(upward)) {
        case .up: send()
        case .left: session.swipeLeft()
        case .right: session.swipeRight()
        case .down: _ = session.cancelGesture()
        case nil: break
        }
    }
}
