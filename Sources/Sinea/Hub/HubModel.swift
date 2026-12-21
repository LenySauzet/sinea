import Foundation
import Observation

@Observable
final class HubModel {
    private static let sectionKey = "hubSection"
    private static let rangeKey = "progressRange"
    private static let dismissedKey = "hubDismissedBanners"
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

    var isSidebarCollapsed: Bool {
        didSet { defaults.set(isSidebarCollapsed, forKey: Self.sidebarCollapsedKey) }
    }

    var progressRange: ProgressRange {
        didSet { defaults.set(progressRange.rawValue, forKey: Self.rangeKey) }
    }

    private(set) var dismissedBanners: Set<String> {
        didSet { defaults.set(dismissedBanners.sorted(), forKey: Self.dismissedKey) }
    }

    var practice = PracticeSessionTracker()

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        section = defaults.string(forKey: Self.sectionKey).flatMap(HubSection.init(rawValue:)) ?? .progress
        settingsTab = defaults.string(forKey: Self.settingsTabKey).flatMap(SettingsTab.init(rawValue:)) ?? .general
        progressRange = defaults.string(forKey: Self.rangeKey).flatMap(ProgressRange.init(rawValue:)) ?? .month
        isSidebarCollapsed = defaults.bool(forKey: Self.sidebarCollapsedKey)
        dismissedBanners = Set(defaults.stringArray(forKey: Self.dismissedKey) ?? [])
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

    func isDismissed(_ banner: String) -> Bool {
        dismissedBanners.contains(banner)
    }

    func dismiss(_ banner: String) {
        dismissedBanners.insert(banner)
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
