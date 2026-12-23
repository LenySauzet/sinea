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
        case 2: perform(.twoFingerTap)
        case 3: perform(.threeFingerTap)
        default: break
        }
    }

    func clickWithTwoFingers() {
        let now = ContinuousClock.now
        if let last = lastTwoFingerClick, now - last < Self.clickEcho { return }
        lastTwoFingerClick = now
        clickedDuringContact = true
        if isGliding { return holdGlideSelection() }
        perform(.twoFingerClick)
    }

    func swipeLeft() {
        perform(.twoFingerSwipeLeft)
    }

    func swipeRight() {
        perform(.twoFingerSwipeRight)
    }

    func holdThreeFingers(_ event: RestingHoldRecognizer.Event) {
        switch event {
        case .began:
            guard let command = EditCommand.bound(to: .threeFingerHold), run(command) else { return }
            gettingStarted.reach(.fixWithGesture)
            cascade?.cancel()
            cascade = Task { [weak self] in
                try? await Task.sleep(for: Self.cascadeDelay)
                var pause = Self.cascadePause
                while let self, !Task.isCancelled, self.fingersOnTrackpad >= 3, self.run(command) {
                    try? await Task.sleep(for: pause)
                    pause = max(pause * Self.cascadeAcceleration, Self.cascadeFastestPause)
                }
            }
        case .ended:
            cascade?.cancel()
        case .moved:
            break
        }
    }

    private func perform(_ motion: TrackpadMotion) {
        guard let command = EditCommand.bound(to: motion), run(command) else { return }
        gettingStarted.reach(.fixWithGesture)
    }

    private func run(_ command: EditCommand) -> Bool {
        switch command {
        case .deleteLetter:
            deleteLetterBackward()
            return true
        case .deleteWord:
            if recording != nil {
                discardRecordedStrokes()
                return false
            }
            if ink != nil {
                cancelInk()
                return false
            }
            guard !state.draft.isEmpty else { return false }
            deleteWordBackward()
            return true
        case .undo, .redo:
            guard recording == nil else { return false }
            if ink != nil { cancelInk() }
            command == .undo ? undo() : redo()
            return true
        }
    }

    func cancelGesture() -> Bool {
        guard ink != nil else { return false }
        cancelInk()
        return true
    }
}
