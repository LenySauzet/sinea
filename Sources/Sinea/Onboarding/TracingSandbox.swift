import Foundation
import Observation
import SineaAssist
import SineaCore

@Observable
final class TracingSandbox {
    private static let exampleStart = Duration.milliseconds(400)
    private static let exampleTap = Duration.milliseconds(90)
    private static let exampleLift = Duration.milliseconds(120)
    private static let exampleHold = Duration.milliseconds(260)
    private static let exampleTick = Duration.milliseconds(8)
    private static let secondsPerKey = 0.055
    private static let minimumGlide = 0.35
    private static let curveSamples = 12
    private static let exampleFade = Duration.milliseconds(450)
    private static let exampleRest = Duration.milliseconds(1500)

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
        let points = examplePath
        guard let first = points.first else { return }
        exampleBeat = beat
        switch beat {
        case .press:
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
        let points = examplePath
        guard points.count > 1 else { return }
        try? await Task.sleep(for: Self.exampleStart)
        while !Task.isCancelled {
            typing.draft = Draft()
            exampleBeat = .press
            await touch(points[0], for: Self.exampleTap)
            try? await Task.sleep(for: Self.exampleLift)
            ghost = points[0]
            typing.contactKeyID = typing.layout.key(at: points[0])?.id
            try? await Task.sleep(for: Self.exampleHold)
            exampleBeat = .slide
            await trace(points)
            typing.draft = Draft(text: exampleWord)
            try? await Task.sleep(for: Self.exampleRest)
        }
    }

    private var examplePath: [Point] {
        let centers = exampleWord.gesturePath.compactMap { typing.layout.key(for: $0)?.center }
        guard centers.count > 1 else { return centers }
        let ends = [centers[0]] + centers + [centers[centers.count - 1]]
        var curve: [Point] = []
        for index in 1..<(ends.count - 2) {
            let (p0, p1, p2, p3) = (ends[index - 1], ends[index], ends[index + 1], ends[index + 2])
            for step in 0..<Self.curveSamples {
                let t = Float(step) / Float(Self.curveSamples)
                let t2 = t * t
                let t3 = t2 * t
                let a = 2 * p1 + (p2 - p0) * t
                let b = (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (3 * p1 - p0 - 3 * p2 + p3) * t3
                curve.append(0.5 * (a + b))
            }
        }
        curve.append(centers[centers.count - 1])
        return Polyline.resample(curve, count: max(2, Int((Polyline.length(of: curve) / 0.05).rounded())))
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
        let glide = max(Double(Polyline.length(of: points)) * Self.secondsPerKey, Self.minimumGlide)
        let start = ContinuousClock.now
        var shown = 1
        while shown < points.count, !Task.isCancelled {
            try? await Task.sleep(for: Self.exampleTick)
            let linear = min((ContinuousClock.now - start) / .seconds(glide), 1)
            let eased = linear * linear * (3 - 2 * linear)
            let due = max(Int((eased * Double(points.count - 1)).rounded()) + 1, shown)
            for point in points[shown..<due] { typing.trail?.extend(to: point) }
            shown = due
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
