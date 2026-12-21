import Foundation
import SineaCore
import Testing

@testable import Sinea

struct HistoryStoreTests {
    let defaults = MemoryDefaults()

    @Test func keepsTheMostRecentDistinctEntriesFirst() {
        let history = HistoryStore(defaults: defaults)
        history.record("one")
        history.record("two")
        history.record("one")
        #expect(history.entries == ["one", "two"])
        #expect(HistoryStore(defaults: defaults).entries == ["one", "two"])
    }

    @Test func keepsTwentyEntries() {
        let history = HistoryStore(defaults: defaults)
        for index in 0..<25 { history.record("entry \(index)") }
        #expect(history.entries.count == 20)
        #expect(history.entries.first == "entry 24")
    }

    @Test func clearForgetsEverything() {
        let history = HistoryStore(defaults: defaults)
        history.record("one")
        history.clear()
        #expect(history.entries.isEmpty)
        #expect(HistoryStore(defaults: defaults).entries.isEmpty)
    }

    @Test func menuTitleKeepsTheFirstLineAndShortensIt() {
        #expect("first line\nsecond".menuTitle == "first line")
        let long = String(repeating: "a", count: 60)
        #expect(long.menuTitle == String(repeating: "a", count: 40) + "…")
        #expect(String(repeating: "b", count: 40).menuTitle.count == 40)
    }
}
