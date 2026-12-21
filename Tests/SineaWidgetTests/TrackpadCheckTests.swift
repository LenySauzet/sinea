import SineaCore
import Testing

@testable import Sinea

struct TrackpadCheckTests {
    private static func conflict(_ values: [String: [String: Any]]) -> TrackpadConflict? {
        TrackpadConflict { key, domain in values[domain]?[key] }
    }

    @Test func defaultSystemGesturesLeaveTheSwipeDownFree() {
        #expect(Self.conflict([:]) == nil)
        #expect(Self.conflict(["com.apple.AppleMultitouchTrackpad": ["TrackpadThreeFingerVertSwipeGesture": 2]]) == nil)
    }

    @Test func appExposeOnThreeFingersConflicts() {
        let values: [String: [String: Any]] = [
            "com.apple.AppleMultitouchTrackpad": ["TrackpadThreeFingerVertSwipeGesture": 2],
            "com.apple.dock": ["showAppExposeGestureEnabled": true],
        ]
        #expect(Self.conflict(values) == .appExpose)
    }

    @Test func appExposeOnFourFingersDoesNotConflict() {
        let values: [String: [String: Any]] = [
            "com.apple.AppleMultitouchTrackpad": ["TrackpadThreeFingerVertSwipeGesture": 0, "TrackpadFourFingerVertSwipeGesture": 2],
            "com.apple.dock": ["showAppExposeGestureEnabled": 1],
        ]
        #expect(Self.conflict(values) == nil)
    }

    @Test func aMagicTrackpadSettingIsReadWhenTheBuiltInOneIsMissing() {
        let values: [String: [String: Any]] = [
            "com.apple.driver.AppleBluetoothMultitouch.trackpad": ["TrackpadThreeFingerDrag": true]
        ]
        #expect(Self.conflict(values) == .threeFingerDrag)
    }

    @Test func theVerdictFollowsTheTrackpadAndTheSetting() {
        #expect(TrackpadVerdict(contacts: .notApplicable(reason: ""), opensWithSwipe: true, conflict: nil, hasSwiped: false) == .noTrackpad)
        #expect(TrackpadVerdict(contacts: .denied(reason: ""), opensWithSwipe: true, conflict: nil, hasSwiped: false) == .unavailable)
        #expect(TrackpadVerdict(contacts: .granted, opensWithSwipe: false, conflict: .appExpose, hasSwiped: false) == .shortcutOnly)
        #expect(TrackpadVerdict(contacts: .granted, opensWithSwipe: true, conflict: .appExpose, hasSwiped: true) == .conflict(.appExpose))
        #expect(TrackpadVerdict(contacts: .granted, opensWithSwipe: true, conflict: nil, hasSwiped: false) == .waiting)
        #expect(TrackpadVerdict(contacts: .granted, opensWithSwipe: true, conflict: nil, hasSwiped: true) == .works)
    }

    @Test func continueWaitsForASwipeOrAnAnsweredConflict() {
        #expect(!TrackpadVerdict.waiting.allowsContinue(hasSwiped: false, hasAddressedConflict: false))
        #expect(!TrackpadVerdict.conflict(.appExpose).allowsContinue(hasSwiped: false, hasAddressedConflict: false))
        #expect(TrackpadVerdict.conflict(.appExpose).allowsContinue(hasSwiped: false, hasAddressedConflict: true))
        #expect(TrackpadVerdict.noTrackpad.allowsContinue(hasSwiped: false, hasAddressedConflict: false))
    }

    @Test func aThreeFingerSwipeDownIsRecognisedAndFingersAreShown() {
        let check = TrackpadCheck { nil }
        var forwarded = 0
        check.forward = { _ in forwarded += 1 }
        for step in 0..<8 {
            let y = 0.7 - Float(step) * 0.04
            check.receive(TrackpadFrame(fingers: [Point(0.3, y), Point(0.5, y), Point(0.7, y)], time: Double(step) * 0.03))
        }
        #expect(check.hasReadContact)
        #expect(check.hasSwiped)
        #expect(check.fingers.count == 3)
        #expect(check.tails.allSatisfy { $0.count > 1 })
        #expect(forwarded == 8)
        check.receive(TrackpadFrame(fingers: [], time: 1))
        #expect(check.fingers.isEmpty)
    }

    @Test func checkingAgainRereadsTheSystemSetting() {
        var current: TrackpadConflict? = .appExpose
        let check = TrackpadCheck { current }
        #expect(check.conflict == .appExpose)
        current = nil
        check.checkSystemGestures()
        #expect(check.conflict == nil)
    }
}
