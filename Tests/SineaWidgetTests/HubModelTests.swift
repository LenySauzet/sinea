import SwiftUI
import Testing

@testable import Sinea

struct HubModelTests {
    @Test func remembersTheLastSection() {
        let defaults = MemoryDefaults()
        #expect(HubModel(defaults: defaults).section == .progress)
        HubModel(defaults: defaults).section = .gestures
        #expect(HubModel(defaults: defaults).section == .gestures)
    }

    @Test func remembersTheProgressRangeAndDefaultsToThirtyDays() {
        let defaults = MemoryDefaults()
        #expect(HubModel(defaults: defaults).progressRange == .month)
        HubModel(defaults: defaults).progressRange = .allTime
        #expect(HubModel(defaults: defaults).progressRange == .allTime)
    }

    @Test func remembersWhetherTheSidebarIsCollapsed() {
        let defaults = MemoryDefaults()
        #expect(!HubModel(defaults: defaults).isSidebarCollapsed)
        HubModel(defaults: defaults).toggleSidebar()
        #expect(HubModel(defaults: defaults).isSidebarCollapsed)
        HubModel(defaults: defaults).toggleSidebar()
        #expect(!HubModel(defaults: defaults).isSidebarCollapsed)
    }

    @Test func sectionsAreNumberedForCommandShortcuts() {
        #expect(HubSection.allCases.map(\.number) == [1, 2, 3, 4, 5])
        #expect(HubSection.gestures.keyEquivalent == "5")
    }

    @Test func settingsOpenAtTheRequestedPaneAndRememberIt() {
        let defaults = MemoryDefaults()
        let model = HubModel(defaults: defaults)
        #expect(!model.showsSettings && model.settingsTab == .general)
        model.showSettings(.privacy)
        #expect(model.showsSettings && model.settingsTab == .privacy)
        model.showsSettings = false
        model.showSettings()
        #expect(model.settingsTab == .privacy)
        #expect(HubModel(defaults: defaults).settingsTab == .privacy)
        #expect(!HubModel(defaults: defaults).showsSettings)
    }

    @Test func goingToASectionClosesSettings() {
        let model = HubModel(defaults: MemoryDefaults())
        model.showSettings(.trackpad)
        model.show(.gestures)
        #expect(model.section == .gestures && !model.showsSettings)
    }

    @Test func settingsPanesStepInSidebarOrder() {
        #expect(SettingsTab.general.previous == nil)
        #expect(SettingsTab.trackpad.next == .permissions)
        #expect(SettingsTab.about.next == nil)
        #expect(SettingsTab.groups.flatMap(\.tabs) + [.about] == SettingsTab.allCases)
    }
}
