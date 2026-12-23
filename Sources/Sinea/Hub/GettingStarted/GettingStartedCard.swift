import SwiftUI

struct GettingStartedCard: View {
    let gettingStarted: GettingStarted
    let start: (GettingStarted.Goal) -> Void
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ViewThatFits(in: .vertical) {
            card(GettingStarted.Goal.allCases)
            card(Array(gettingStarted.pending.prefix(3)))
            card([])
        }
        .contextMenu {
            Button("Hide Get Started", action: gettingStarted.dismiss)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Get started")
        .accessibilityValue(gettingStarted.progressTitle)
    }

    private func card(_ goals: [GettingStarted.Goal]) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.group, style: .continuous)
        return VStack(alignment: .leading, spacing: 0) {
            header
            ChecklistProgress(fraction: gettingStarted.fraction, isComplete: gettingStarted.isComplete)
                .padding(.top, 10)
            if !goals.isEmpty {
                VStack(spacing: 0) {
                    ForEach(goals) { goal in
                        GoalRow(goal: goal, isDone: gettingStarted.reached.contains(goal)) { start(goal) }
                    }
                }
                .padding(.horizontal, -6)
                .padding(.top, 8)
                .padding(.bottom, -4)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(shape.fill(colorScheme == .dark ? Color.white.opacity(0.035) : Color.white.opacity(0.55)))
        .overlay(shape.strokeBorder(Palette.Line.hairline, lineWidth: 0.5))
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            ZStack(alignment: .leading) {
                if gettingStarted.isComplete {
                    AccentedText("You’re *all set*", role: .sidebarCard)
                        .transition(reduceMotion ? .opacity : .materialize(scale: 0.9, blur: 4, anchor: .leading))
                } else {
                    Text("Get started")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Palette.Ink.primary)
                        .transition(reduceMotion ? .opacity : .materialize(scale: 1, blur: 4, anchor: .leading))
                }
            }
            .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Space.xs)
            Text(gettingStarted.progressTitle)
                .textRole(.caption)
                .foregroundStyle(Palette.Ink.tertiary)
                .contentTransition(.numericText(value: gettingStarted.fraction))
                .fixedSize()
            if !gettingStarted.isComplete { menu }
        }
        .frame(height: 18)
        .animation(Motion.adaptive(Motion.settle, reduceMotion: reduceMotion), value: gettingStarted.reached)
    }

    private var menu: some View {
        Menu {
            Button("Hide Get Started", action: gettingStarted.dismiss)
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 11, weight: .semibold))
                .frame(width: 18, height: 14)
                .contentShape(Rectangle())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .foregroundStyle(Palette.Ink.tertiary)
        .fixedSize()
        .interactivePointer()
        .accessibilityLabel("Get Started Options")
    }
}
