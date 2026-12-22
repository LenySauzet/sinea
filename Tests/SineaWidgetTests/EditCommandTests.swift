import Testing

@testable import Sinea

struct EditCommandTests {
    @Test func everyEditCommandHasATrackpadMotion() {
        for command in EditCommand.allCases {
            #expect(!command.motions.isEmpty)
        }
        #expect(TrackpadMotion.allCases.allSatisfy { EditCommand.bound(to: $0) != nil })
    }

    @Test func mapsTheEditGestures() {
        #expect(EditCommand.bound(to: .twoFingerTap) == .deleteLetter)
        #expect(EditCommand.bound(to: .threeFingerTap) == .deleteWord)
        #expect(EditCommand.bound(to: .twoFingerSwipeLeft) == .undo)
        #expect(EditCommand.bound(to: .twoFingerSwipeRight) == .redo)
    }

    @Test func describesTheGesturesItIsBoundTo() {
        #expect(EditCommand.deleteWord.instructions == "Tap with three fingers, or click with two fingers. Hold them down to keep going.")
        #expect(EditCommand.undo.instructions == "Swipe left with two fingers.")
        let edit = GestureGroup.all(shortcut: nil, opensWithSwipe: true, showsPill: true)[2].gestures
        #expect(edit.first { $0.demo == .redo }?.detail == EditCommand.redo.instructions)
    }
}
