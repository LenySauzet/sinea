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

    @Test func sectionsAreNumberedForCommandShortcuts() {
        #expect(HubSection.allCases.map(\.number) == [1, 2, 3, 4, 5])
        #expect(HubSection.gestures.keyEquivalent == "5")
    }
}
