import SineaCore
import SwiftUI

struct MilestoneList: View {
    private static let visibleCount = 5

    let milestones: [Milestone]
    let today: Day
    @State private var showsAll = false

    var body: some View {
        let shown = showsAll ? milestones : Array(milestones.prefix(Self.visibleCount))
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(shown.enumerated()), id: \.offset) { index, milestone in
                VStack(spacing: 0) {
                    HStack(alignment: .firstTextBaseline, spacing: 0) {
                        Text(DisplayFormat.day(milestone.day, today: today))
                            .textRole(.caption)
                            .foregroundStyle(Palette.Ink.tertiary)
                            .frame(width: 64, alignment: .leading)
                        Text(milestone.sentence)
                            .textRole(.body)
                            .foregroundStyle(Palette.Ink.primary)
                        Spacer(minLength: 0)
                    }
                    .frame(minHeight: 34)
                    .accessibilityElement(children: .combine)
                    if index < shown.count - 1 {
                        Rectangle().fill(Palette.Line.separator).frame(height: 1).padding(.leading, 64)
                    }
                }
            }
            if milestones.count > Self.visibleCount {
                Button(showsAll ? "Show Fewer" : "Show All") { showsAll.toggle() }
                    .buttonStyle(.link)
                    .padding(.leading, 64)
                    .padding(.top, Space.s)
            }
        }
    }
}
