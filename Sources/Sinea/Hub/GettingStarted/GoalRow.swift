import SwiftUI

struct GoalRow: View {
    let goal: GettingStarted.Goal
    let isDone: Bool
    let start: () -> Void
    @State private var isHovered = false
    @Environment(\.pinnedInteraction) private var pinned
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let hovered = !isDone && (pinned?.isHovered ?? isHovered)
        let shape = RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
        Button(action: start) {
            HStack(spacing: 9) {
                GoalMark(isDone: isDone, isHovered: hovered)
                Text(goal.title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(isDone ? Palette.Ink.tertiary : hovered ? Palette.Ink.primary : Palette.Ink.secondary)
                    .lineLimit(1)
                    .animation(Motion.state, value: isDone)
                Spacer(minLength: 0)
            }
            .overlay(alignment: .trailing) {
                Image(systemName: "arrow.right")
                    .font(.system(size: 9.5, weight: .semibold))
                    .foregroundStyle(Palette.Ink.tertiary)
                    .opacity(hovered ? 1 : 0)
                    .offset(x: hovered || reduceMotion ? 0 : -4)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 6)
            .frame(height: 24)
            .background(shape.fill(hovered ? Palette.Navigation.panelHover : .clear))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .interactivePointer()
        .hoverState($isHovered)
        .allowsHitTesting(!isDone)
        .richTooltip(goal.hint, alignment: .trailing, isEnabled: !isDone)
        .accessibilityLabel(goal.title)
        .accessibilityValue(isDone ? "Done" : "To do")
    }
}
