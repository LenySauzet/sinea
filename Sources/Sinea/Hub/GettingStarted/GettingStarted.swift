import Foundation
import Observation

@Observable
final class GettingStarted {
    private static let reachedKey = "gettingStartedReached"
    private static let dismissedKey = "gettingStartedDismissed"

    private(set) var reached: Set<Goal>
    private(set) var isDismissed: Bool
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        reached = Set((defaults.stringArray(forKey: Self.reachedKey) ?? []).compactMap(Goal.init(rawValue:)))
        isDismissed = defaults.bool(forKey: Self.dismissedKey)
    }

    var isComplete: Bool {
        reached.count == Goal.allCases.count
    }

    var pending: [Goal] {
        Goal.allCases.filter { !reached.contains($0) }
    }

    var fraction: Double {
        Double(reached.count) / Double(Goal.allCases.count)
    }

    var progressTitle: String {
        "\(reached.count) of \(Goal.allCases.count)"
    }

    func reach(_ goal: Goal) {
        reach([goal])
    }

    func reach(_ goals: Set<Goal>) {
        guard !goals.isSubset(of: reached) else { return }
        reached.formUnion(goals)
        defaults.set(Goal.allCases.filter(reached.contains).map(\.rawValue), forKey: Self.reachedKey)
    }

    func dismiss() {
        guard !isDismissed else { return }
        isDismissed = true
        defaults.set(true, forKey: Self.dismissedKey)
    }

    static func evidence(settings: SettingsStore, stats: StatsStore) -> Set<Goal> {
        var goals: Set<Goal> = []
        if stats.stats.tracedWords > 0 { goals.insert(.traceWord) }
        if stats.stats.words > 0 { goals.insert(.sendText) }
        if !settings.customWords.isEmpty { goals.insert(.addWord) }
        if !settings.snippets.isEmpty { goals.insert(.createSnippet) }
        return goals
    }
}
