import SineaCore
import SwiftUI

struct MilestoneList: View {
    private static let visibleCount = 5

    let milestones: [Milestone]
    let today: Day
    @State private var showsAll = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let shown = showsAll ? milestones : Array(milestones.prefix(Self.visibleCount))
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("Milestones")
                    .textRole(.headline)
                    .foregroundStyle(Palette.Ink.primary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if milestones.count > Self.visibleCount {
                    Button(showsAll ? "Show Fewer" : "Show All \(milestones.count)") {
                        withAnimation(Motion.adaptive(Motion.insert, reduceMotion: reduceMotion)) { showsAll.toggle() }
                    }
                    .buttonStyle(.pill(.quiet, size: .small))
                }
            }
            .padding(.bottom, Space.s)
            ForEach(Array(shown.enumerated()), id: \.offset) { index, milestone in
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    Text(DisplayFormat.day(milestone.day, today: today))
                        .textRole(.caption)
                        .foregroundStyle(Palette.Ink.tertiary)
                        .frame(width: 84, alignment: .leading)
                    Text(milestone.sentence)
                        .textRole(.body)
                        .foregroundStyle(Palette.Ink.primary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 9)
                .overlay(alignment: .top) {
                    if index > 0 {
                        Rectangle().fill(Palette.Line.hairline).frame(height: 0.5).padding(.leading, 84)
                    }
                }
                .accessibilityElement(children: .combine)
                .transition(.opacity)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}
