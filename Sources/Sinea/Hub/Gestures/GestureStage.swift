import SwiftUI

struct GestureStage: View {
    let gesture: GestureDemo
    let isPlaying: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Palette.Surface.well
            TrackpadDemo(motion: motion, isPlaying: isPlaying && !reduceMotion)
                .scaleEffect(2.4)
        }
        .clipped()
        .accessibilityHidden(true)
    }

    private var motion: GestureMotion {
        switch gesture {
        case .openAnywhere: .swipe(fingers: 3, .down)
        case .openFromPill: .pill
        case .close: .swipe(fingers: 2, .down)
        case .trace: .trace
        case .sentence: .sentence
        case .send: .swipe(fingers: 2, .up)
        case .sendAsTraced: .keys(["⌥", "return"])
        case .typeKey: .click(fingers: 1)
        case .deleteLetter: .tap(fingers: 2)
        case .deleteWord: .swipe(fingers: 2, .left)
        case .undo: .swipe(fingers: 2, .right)
        case .redo: .tap(fingers: 3)
        case .moveCursor: .restThenMove
        case .otherReadings: .doubleClickWord
        }
    }
}
