import Testing

@testable import Sinea

struct GestureGroupTests {
    @Test func coversEveryGestureInThreeGroups() {
        let groups = GestureGroup.all(shortcut: .optionSpace, opensWithSwipe: true, showsPill: true)
        #expect(groups.map(\.title) == ["Open and close", "Write and send", "Edit"])
        #expect(groups.map(\.gestures.count) == [3, 5, 6])
        #expect(groups[0].gestures[0].keys == [["⌥", "Space"]])
        #expect(groups.flatMap(\.gestures).allSatisfy { !$0.isTurnedOff })
    }

    @Test func gesturesTurnedOffInSettingsSaySo() {
        let groups = GestureGroup.all(shortcut: nil, opensWithSwipe: false, showsPill: false)
        let open = groups[0].gestures
        #expect(open[0].isTurnedOff && open[1].isTurnedOff && !open[2].isTurnedOff)
        #expect(open[0].keys.isEmpty)
        #expect(open[0].spokenDescription == "Open anywhere. Swipe down with three fingers, in any app. Turned off in Settings.")
        #expect(open[2].spokenDescription == "Close. Swipe down with two fingers. Cancels a trace first. Keys: esc, or Command W.")
    }

    @Test func theDemoPlaysThenRestsOnItsLastFrame() {
        #expect(GestureMotion.progress(after: 0, loop: 2.6, rest: 0.8) == 0)
        #expect(GestureMotion.progress(after: 1.3, loop: 2.6, rest: 0.8) == 0.5)
        #expect(GestureMotion.progress(after: 3, loop: 2.6, rest: 0.8) == 1)
        #expect(GestureMotion.progress(after: 3.45, loop: 2.6, rest: 0.8) < 0.01)
    }
}
