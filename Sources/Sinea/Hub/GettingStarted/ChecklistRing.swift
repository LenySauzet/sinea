import SwiftUI

struct ChecklistRing: View {
    let reached: Int
    let fraction: Double
    let isComplete: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Circle().stroke(Palette.Line.separator, lineWidth: 2)
            Text("\(reached)")
                .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                .foregroundStyle(Palette.Ink.secondary)
                .contentTransition(.numericText(value: Double(reached)))
                .opacity(isComplete ? 0 : 1)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(Palette.Signal.accent, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .rotationEffect(.degrees(-90))
            GoalMark(isDone: isComplete)
                .scaleEffect(isComplete ? 1 : 0.6)
                .opacity(isComplete ? 1 : 0)
        }
        .frame(width: 20, height: 20)
        .animation(Motion.adaptive(Motion.checklistProgress, reduceMotion: reduceMotion), value: fraction)
        .animation(Motion.adaptive(Motion.checkFill, reduceMotion: reduceMotion), value: isComplete)
        .accessibilityHidden(true)
    }
}
