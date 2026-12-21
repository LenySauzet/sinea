import Foundation
import SineaCore

extension TypingSession {
    private static let clickEcho: Duration = .milliseconds(150)
    private static let cascadeDelay: Duration = .milliseconds(420)
    private static let cascadePause: Duration = .milliseconds(170)
    private static let cascadeFastestPause: Duration = .milliseconds(70)
    private static let cascadeAcceleration = 0.82

    func handleTrackpadContact(fingerCount: Int) {
        fingersOnTrackpad = fingerCount
        if fingerCount == 0 {
            clickedDuringContact = false
            cascade?.cancel()
        }
        guard let current = ink else { return }
        switch fingerCount {
        case 0:
            if current.sawSeveralFingers {
                cancelInk()
            } else if current.touchedSinceStart {
                finishInk()
                lastLiftCompletion = .now
            }
        case 1:
            guard !current.touchedSinceStart else { return }
            ink?.touchedSinceStart = true
            if !current.startedUnderFinger { haptics.play(.step) }
        default:
            ink?.sawSeveralFingers = true
        }
    }

    func handleTap(fingers: Int) {
        guard !clickedDuringContact else { return }
        switch fingers {
        case 2:
            deleteLetterBackward()
        case 3:
            if ink != nil { cancelInk() }
            redo()
        default:
            break
        }
    }

    func clickWithTwoFingers() {
        let now = ContinuousClock.now
        if let last = lastTwoFingerClick, now - last < Self.clickEcho { return }
        lastTwoFingerClick = now
        clickedDuringContact = true
        if isGliding { return holdGlideSelection() }
        if ink != nil { return cancelInk() }
        if recording != nil { return discardRecordedStrokes() }
        guard !state.draft.isEmpty else { return }
        deleteWordBackward()
    }

    func swipeLeft() {
        if recording != nil { return discardRecordedStrokes() }
        if ink != nil { return cancelInk() }
        guard !state.draft.isEmpty else { return }
        deleteWordBackward()
        cascade?.cancel()
        cascade = Task { [weak self] in
            try? await Task.sleep(for: Self.cascadeDelay)
            var pause = Self.cascadePause
            while let self, !Task.isCancelled, self.fingersOnTrackpad >= 2, !self.state.draft.isEmpty {
                self.deleteWordBackward()
                try? await Task.sleep(for: pause)
                pause = max(pause * Self.cascadeAcceleration, Self.cascadeFastestPause)
            }
        }
    }

    func swipeRight() {
        guard recording == nil else { return }
        if ink != nil { cancelInk() }
        undo()
    }

    func cancelGesture() -> Bool {
        guard ink != nil else { return false }
        cancelInk()
        return true
    }
}
