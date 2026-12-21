import CoreGraphics
import Foundation

final class GestureTail {
    private static let longestTail = Duration.seconds(2)

    private lazy var tap = EventTap(location: .cgSessionEventTap, events: [.scrollWheel]) { [unowned self] _, event in
        !swallows(event)
    }
    private var deadline = ContinuousClock.now
    private var gestureEnded = false

    func swallowRemainder() {
        deadline = .now + Self.longestTail
        gestureEnded = false
        tap.enable()
    }

    private func swallows(_ event: CGEvent) -> Bool {
        let phase = event.getIntegerValueField(.scrollWheelEventScrollPhase)
        let momentum = event.getIntegerValueField(.scrollWheelEventMomentumPhase)
        let startsAnotherGesture = phase == Int64(CGScrollPhase.began.rawValue) && gestureEnded
        let isWheel = phase == 0 && momentum == 0
        guard ContinuousClock.now < deadline, !startsAnotherGesture, !isWheel else {
            stop()
            return false
        }
        if phase == Int64(CGScrollPhase.ended.rawValue) || phase == Int64(CGScrollPhase.cancelled.rawValue) {
            gestureEnded = true
        }
        if momentum == Int64(CGMomentumScrollPhase.end.rawValue) { stop() }
        return true
    }

    private func stop() {
        deadline = .now
        tap.disable()
    }
}
