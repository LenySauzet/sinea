import Foundation
import Observation

@Observable
final class OnboardingModel {
    private enum Key {
        static let completed = "onboardingCompleted"
        static let skipped = "onboardingSkipped"
        static let firstSentence = "onboardingFirstSentence"
        static let offeredLoginItem = "onboardingOfferedLoginItem"
        static let legacySeen = "hasSeenWelcome"
    }

    var step: OnboardingStep {
        didSet {
            guard step != oldValue else { return }
            isContinueBlocked = false
            isMovingForward = step > oldValue
        }
    }

    private(set) var isMovingForward = true

    var isContinueBlocked = false
    var isConfirmingSetUpLater = false
    var hasPlayedWelcome = false

    private(set) var completed: Set<OnboardingStep> {
        didSet { defaults.set(completed.map(\.rawValue), forKey: Key.completed) }
    }

    private(set) var skipped: Set<OnboardingStep> {
        didSet { defaults.set(skipped.map(\.rawValue), forKey: Key.skipped) }
    }

    private(set) var firstSentence: FirstSentence? {
        didSet { defaults.set(firstSentence.flatMap { try? JSONEncoder().encode($0) }, forKey: Key.firstSentence) }
    }

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        var completed = Self.steps(defaults.array(forKey: Key.completed))
        if defaults.bool(forKey: Key.legacySeen) { completed.insert(.done) }
        self.completed = completed
        skipped = Self.steps(defaults.array(forKey: Key.skipped))
        firstSentence = defaults.data(forKey: Key.firstSentence).flatMap { try? JSONDecoder().decode(FirstSentence.self, from: $0) }
        step = .welcome
        step = resumeStep
    }

    var isFinished: Bool {
        completed.contains(.done)
    }

    var isReduced: Bool {
        !skipped.isEmpty
    }

    var skippedSteps: [OnboardingStep] {
        OnboardingStep.allCases.filter(skipped.contains)
    }

    var resumeStep: OnboardingStep {
        OnboardingStep.allCases.first { !completed.contains($0) && !skipped.contains($0) } ?? .done
    }

    func isDone(_ step: OnboardingStep) -> Bool {
        completed.contains(step) || step < self.step
    }

    func advance() {
        completed.insert(step)
        skipped.remove(step)
        step = following(step)
    }

    func back() {
        if let previous = OnboardingStep.allCases.last(where: { $0 < step && !skipped.contains($0) }) { step = previous }
    }

    func skip() {
        guard step != .done else { return }
        skipped.insert(step)
        step = following(step)
    }

    func skipRemaining() {
        skipped.formUnion(OnboardingStep.allCases.filter { $0 >= step && $0 != .done && !completed.contains($0) })
        step = .done
    }

    func resume(_ step: OnboardingStep) {
        self.step = step
    }

    func record(_ sentence: FirstSentence) {
        firstSentence = sentence
    }

    func offersLoginItem() -> Bool {
        guard !defaults.bool(forKey: Key.offeredLoginItem) else { return false }
        defaults.set(true, forKey: Key.offeredLoginItem)
        return true
    }

    func restart() {
        completed.remove(.done)
        skipped = []
        step = .welcome
    }

    private func following(_ step: OnboardingStep) -> OnboardingStep {
        let reduced = isReduced
        return OnboardingStep.allCases.first { $0 > step && !skipped.contains($0) && !(reduced && completed.contains($0)) } ?? .done
    }

    private static func steps(_ values: [Any]?) -> Set<OnboardingStep> {
        Set((values as? [Int] ?? []).compactMap(OnboardingStep.init(rawValue:)))
    }
}
