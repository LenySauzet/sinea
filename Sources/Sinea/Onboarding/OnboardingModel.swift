import Foundation
import Observation

@Observable
final class OnboardingModel {
    private enum Key {
        static let completed = "onboardingCompleted"
        static let skipped = "onboardingSkipped"
        static let legacySeen = "hasSeenWelcome"
    }

    var step: OnboardingStep {
        didSet { if step != oldValue { isContinueBlocked = false } }
    }

    var isContinueBlocked = false
    private(set) var attempt = 0

    private(set) var completed: Set<OnboardingStep> {
        didSet { defaults.set(completed.map(\.rawValue), forKey: Key.completed) }
    }

    private(set) var skipped: Set<OnboardingStep> {
        didSet { defaults.set(skipped.map(\.rawValue), forKey: Key.skipped) }
    }

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        var completed = Self.steps(defaults.array(forKey: Key.completed))
        if defaults.bool(forKey: Key.legacySeen) { completed.insert(.done) }
        self.completed = completed
        skipped = Self.steps(defaults.array(forKey: Key.skipped))
        step = .welcome
        step = resumeStep
    }

    var isFinished: Bool {
        completed.contains(.done)
    }

    var isReduced: Bool {
        !skipped.isEmpty
    }

    var resumeStep: OnboardingStep {
        OnboardingStep.allCases.first { !completed.contains($0) && !skipped.contains($0) } ?? .done
    }

    func isDone(_ step: OnboardingStep) -> Bool {
        completed.contains(step) || step < self.step
    }

    func advance() {
        completed.insert(step)
        if let next = step.next { step = next }
    }

    func back() {
        if let previous = step.previous { step = previous }
    }

    func skipRemaining() {
        skipped.formUnion(OnboardingStep.allCases.filter { $0 >= step && $0 != .done && !completed.contains($0) })
        step = .done
    }

    func tryAgain() {
        attempt += 1
    }

    func performQuietAction() {
        switch step {
        case .permissions, .trackpad: skipRemaining()
        case .firstSentence: tryAgain()
        case .welcome, .summon, .done: break
        }
    }

    func restart() {
        completed.remove(.done)
        skipped = []
        step = .welcome
    }

    private static func steps(_ values: [Any]?) -> Set<OnboardingStep> {
        Set((values as? [Int] ?? []).compactMap(OnboardingStep.init(rawValue:)))
    }
}
