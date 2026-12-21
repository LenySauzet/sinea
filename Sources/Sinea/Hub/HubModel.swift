import Foundation
import Observation

@Observable
final class HubModel {
    private static let sectionKey = "hubSection"
    private static let rangeKey = "progressRange"

    var section: HubSection {
        didSet { defaults.set(section.rawValue, forKey: Self.sectionKey) }
    }

    var progressRange: ProgressRange {
        didSet { defaults.set(progressRange.rawValue, forKey: Self.rangeKey) }
    }

    var practice = PracticeSessionTracker()

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        section = defaults.string(forKey: Self.sectionKey).flatMap(HubSection.init(rawValue:)) ?? .progress
        progressRange = defaults.string(forKey: Self.rangeKey).flatMap(ProgressRange.init(rawValue:)) ?? .month
    }
}
