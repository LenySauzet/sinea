import SwiftUI
import Testing

@testable import Sinea

struct HubModelTests {
    @Test func everyLaunchLandsOnHomeWhileTheSessionKeepsItsSection() {
        let defaults = MemoryDefaults()
        let model = HubModel(defaults: defaults)
        #expect(model.section == .home)
        model.show(.gestures)
        #expect(model.section == .gestures)
        #expect(HubModel(defaults: defaults).section == .home)
    }

    @Test func remembersTheInsightsRangeAndDefaultsToThirtyDays() {
        let defaults = MemoryDefaults()
        #expect(HubModel(defaults: defaults).insightsRange == .month)
        HubModel(defaults: defaults).insightsRange = .allTime
        #expect(HubModel(defaults: defaults).insightsRange == .allTime)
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
        #expect(HubSection.allCases.map(\.number) == [1, 2, 3, 4, 5, 6])
        #expect(HubSection.home.keyEquivalent == "1")
        #expect(HubSection.gestures.keyEquivalent == "6")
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

    @Test func startingAnAddOpensItsSectionAndLeavesTheRequestForIt() {
        let model = HubModel(defaults: MemoryDefaults())
        model.showSettings()
        model.startAdding(in: .snippets)
        #expect(model.section == .snippets && model.pendingAdd == .snippets && !model.showsSettings)
    }

    @Test func oneTitlebarPopoverAtATimeClosedBySettingsAndNavigation() {
        let model = HubModel(defaults: MemoryDefaults())
        #expect(model.titlebarPopover == nil)
        model.titlebarPopover = .appearance
        model.titlebarPopover = .inbox
        #expect(model.titlebarPopover == .inbox)
        model.showSettings(.general)
        #expect(model.titlebarPopover == nil)
        model.showsSettings = false
        model.titlebarPopover = .menu
        model.show(.dictionary)
        #expect(model.titlebarPopover == nil)
        #expect(!HubModel(defaults: MemoryDefaults()).showsSettings)
    }

    @Test func settingsPanesStepInSidebarOrder() {
        #expect(SettingsTab.general.previous(showingLicense: true) == nil)
        #expect(SettingsTab.trackpad.next(showingLicense: false) == .permissions)
        #expect(SettingsTab.about.next(showingLicense: true) == nil)
        #expect(SettingsTab.about.previous(showingLicense: false) == .privacy)
        #expect(SettingsTab.about.previous(showingLicense: true) == .license)
        #expect(SettingsTab.groups.flatMap(\.tabs) + [.license, .about] == SettingsTab.allCases)
    }
}
