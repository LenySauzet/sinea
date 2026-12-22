import Foundation
import Observation
import SineaAssist
import SineaCore

@Observable
final class TracingSandbox {
    private static let exampleStart = Duration.milliseconds(600)
    private static let exampleTap = Duration.milliseconds(220)
    private static let exampleHold = Duration.milliseconds(700)
    private static let exampleTick = Duration.milliseconds(16)
    private static let examplePointsPerSecond = 22.0
    private static let exampleFade = Duration.milliseconds(450)
    private static let exampleRest = Duration.milliseconds(2200)

    let typing: TypingState
    var draftHeight = Metrics.draftMinimumHeight
    private(set) var traced: String?
    private(set) var result: FirstSentence?
    private(set) var ghost: Point?
    private(set) var exampleBeat: ExampleBeat?

    @ObservationIgnored var onSend: (FirstSentence) -> Void = { _ in }
    @ObservationIgnored private let settings: SettingsStore
    @ObservationIgnored private let permissions: PermissionCenter
    @ObservationIgnored private let reviser = Reviser()
    @ObservationIgnored private let cleanUp: ((String) async -> String?)?

    init(settings: SettingsStore, permissions: PermissionCenter, cleanUp: ((String) async -> String?)? = nil) {
        self.settings = settings
        self.permissions = permissions
        self.cleanUp = cleanUp
        typing = TypingState(layout: .make(settings.layout))
    }

    var prompt: String {
        settings.language == .french ? "bonjour et bienvenue" : "hello and welcome"
    }

    private var exampleWord: String {
        prompt.split(separator: " ").first.map(String.init) ?? prompt
    }

    func prepare() {
        if typing.layout.id != settings.layout { typing.layout = .make(settings.layout) }
        if settings.revisesText { reviser.prepare(vocabulary: settings.customWords) }
    }

    func tryAgain() {
        traced = nil
        result = nil
    }

    func record(_ text: String, tally: SessionTally, confirmedAt: Date) {
        let words = Tokenizer.words(in: text).count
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

    func showExample(at beat: ExampleBeat) {
        let points = typing.layout.trace(for: exampleWord)
        guard let first = points.first else { return }
        exampleBeat = beat
        switch beat {
        case .tap, .hold:
            typing.draft = Draft()
            ghost = first
            typing.contactKeyID = typing.layout.key(at: first)?.id
        case .slide:
            typing.trail = Trail(startingAt: first)
            for point in points.dropFirst() { typing.trail?.extend(to: point) }
            ghost = points.last
            typing.draft = Draft(text: exampleWord)
        }
    }

    func playExample() async {
        let points = typing.layout.trace(for: exampleWord)
        guard points.count > 1 else { return }
        try? await Task.sleep(for: Self.exampleStart)
        while !Task.isCancelled {
            typing.draft = Draft()
            exampleBeat = .tap
            try? await Task.sleep(for: Self.exampleTap)
            await touch(points[0], for: Self.exampleTap)
            try? await Task.sleep(for: Self.exampleTap * 2)
            exampleBeat = .hold
            ghost = points[0]
            typing.contactKeyID = typing.layout.key(at: points[0])?.id
            try? await Task.sleep(for: Self.exampleHold)
            exampleBeat = .slide
            await trace(points)
            typing.draft = Draft(text: exampleWord)
            try? await Task.sleep(for: Self.exampleRest)
        }
    }

    private func touch(_ point: Point, for duration: Duration) async {
        ghost = point
        typing.contactKeyID = typing.layout.key(at: point)?.id
        try? await Task.sleep(for: duration)
        ghost = nil
        typing.contactKeyID = nil
    }

    private func trace(_ points: [Point]) async {
        typing.trail = Trail(startingAt: points[0])
        let start = ContinuousClock.now
        var shown = 1
        while shown < points.count, !Task.isCancelled {
            try? await Task.sleep(for: Self.exampleTick)
            let due = min(Int((ContinuousClock.now - start) / .seconds(1) * Self.examplePointsPerSecond) + 1, points.count)
            for point in points[shown..<max(due, shown)] { typing.trail?.extend(to: point) }
            shown = max(due, shown)
            ghost = points[shown - 1]
            typing.contactKeyID = typing.layout.key(at: points[shown - 1])?.id
        }
        let ending = Trail.Ending(isAccepted: true, date: .now)
        typing.trail?.ending = ending
        ghost = nil
        typing.contactKeyID = nil
        try? await Task.sleep(for: Self.exampleFade)
        if typing.trail?.ending == ending { typing.trail = nil }
    }

    private func clean(_ text: String) async -> String? {
        if let cleanUp { return await cleanUp(text) }
        return await reviser.revise(text)
    }
}
