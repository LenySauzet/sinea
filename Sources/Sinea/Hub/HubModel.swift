import Foundation
import Observation

@Observable
final class HubModel {
    private static let sectionKey = "hubSection"
    private static let rangeKey = "progressRange"
    private static let figuresKey = "hubSeenFigures"
    private static let settingsTabKey = "settingsTab"
    private static let sidebarCollapsedKey = "hubSidebarCollapsed"

    var section: HubSection {
        didSet { defaults.set(section.rawValue, forKey: Self.sectionKey) }
    }

    var settingsTab: SettingsTab {
        didSet { defaults.set(settingsTab.rawValue, forKey: Self.settingsTabKey) }
    }

    var showsSettings = false

    var gestureDemo = GestureDemo.openAnywhere
    var showsWhatsNew = false

    var isSidebarCollapsed: Bool {
        didSet { defaults.set(isSidebarCollapsed, forKey: Self.sidebarCollapsedKey) }
    }

    var insightsRange: InsightsRange {
        didSet { defaults.set(insightsRange.rawValue, forKey: Self.rangeKey) }
    }

    var practice = PracticeSessionTracker()

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        section = defaults.string(forKey: Self.sectionKey).flatMap(HubSection.init(rawValue:)) ?? .home
        settingsTab = defaults.string(forKey: Self.settingsTabKey).flatMap(SettingsTab.init(rawValue:)) ?? .general
        insightsRange = defaults.string(forKey: Self.rangeKey).flatMap(InsightsRange.init(rawValue:)) ?? .month
        isSidebarCollapsed = defaults.bool(forKey: Self.sidebarCollapsedKey)
    }

    func showSettings(_ tab: SettingsTab? = nil) {
        if let tab { settingsTab = tab }
        showsSettings = true
    }

    func toggleSidebar() {
        isSidebarCollapsed.toggle()
    }

    func show(_ destination: HubSection) {
        section = destination
        showsSettings = false
    }

    func seenFigure(_ name: String) -> Double? {
        (defaults.dictionary(forKey: Self.figuresKey)?[name] as? NSNumber)?.doubleValue
    }

    func noteSeen(_ figures: [String: Double]) {
        var stored = defaults.dictionary(forKey: Self.figuresKey) ?? [:]
        for (name, value) in figures { stored[name] = value }
        defaults.set(stored, forKey: Self.figuresKey)
    }
}
