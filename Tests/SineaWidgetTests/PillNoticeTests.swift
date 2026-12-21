import Foundation
import Testing

@testable import Sinea

struct PillNoticeTests {
    @Test func theNewestNoticeWinsAndKeepsItsDestination() {
        let overlay = OverlayModel()
        overlay.post("Copied · press ⌘ V to paste")
        overlay.post("Copied · click to let Sinea type", opening: .settings(.permissions))
        #expect(overlay.notice?.text == "Copied · click to let Sinea type")
        #expect(overlay.notice?.destination == .settings(.permissions))
    }

    @Test func anIdenticalNoticeStaysQuietForTenMinutes() {
        let overlay = OverlayModel()
        let start = Date(timeIntervalSinceReferenceDate: 0)
        #expect(overlay.post("Path copied", at: start))
        overlay.notice = nil
        #expect(!overlay.post("Path copied", at: start.addingTimeInterval(60)))
        #expect(overlay.notice == nil)
        #expect(overlay.post("Path copied", at: start.addingTimeInterval(OverlayModel.repeatedNoticeQuietTime)))
    }

    @Test func noticesFitInThePill() {
        let notices = [
            "Copied · press ⌘ V to paste", "Copied · click to let Sinea type", "Sent as traced · cleanup is off",
            "Sent as traced · cleanup took too long", "⌥ Space is taken · click to change", "Practice is in French for now",
            "Practice needs saved traces", "Path copied",
        ]
        #expect(notices.allSatisfy { $0.count <= 40 })
    }

    @Test func theAppExposeSwipeOnlyClashesWithThreeFingers() {
        #expect(AppExposeGesture.conflicts(isEnabled: true, threeFingerVertical: 2))
        #expect(!AppExposeGesture.conflicts(isEnabled: true, threeFingerVertical: 0))
        #expect(!AppExposeGesture.conflicts(isEnabled: nil, threeFingerVertical: 2))
    }
}
