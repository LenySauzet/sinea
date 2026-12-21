import Foundation
import Observation

@Observable
final class HubModel {
    private static let sectionKey = "hubSection"

    var section: HubSection {
        didSet { defaults.set(section.rawValue, forKey: Self.sectionKey) }
    }

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        section = defaults.string(forKey: Self.sectionKey).flatMap(HubSection.init(rawValue:)) ?? .progress
    }
}
