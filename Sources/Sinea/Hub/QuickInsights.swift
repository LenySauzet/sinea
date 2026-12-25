import SineaCore
import SwiftUI

struct QuickInsights: View {
    private struct Tally: Identifiable {
        let figure: String
        let value: Double
        let label: String

        var id: String { label }
    }

    let log: ActivityLog
    let today: Day
    let isStacked: Bool
    let seeAll: () -> Void
    @State private var isLinkHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isStacked {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(tallies) { row($0) }
                }
                .padding(.vertical, Space.s)
            } else {
                HStack(spacing: Space.l) {
                    ForEach(tallies) { row($0).frame(maxWidth: .infinity, alignment: .leading) }
                }
                .padding(.vertical, Space.s)
            }
            Rectangle().fill(Palette.Line.hairline).frame(height: 0.5)
            link
        }
        .padding(.horizontal, Space.l)
        .cardSurface()
    }

    private func row(_ tally: Tally) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            Text(tally.figure)
                .displayRole(.tally)
                .foregroundStyle(Palette.Ink.primary)
                .slidingNumber(tally.value)
            Text(tally.label)
                .textRole(.body)
                .foregroundStyle(Palette.Ink.secondary)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(height: Metrics.Home.insightRowHeight, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var link: some View {
        Button(action: seeAll) {
            HStack(spacing: 6) {
                Text("See All Insights")
                Image(systemName: "arrow.right")
                    .font(.system(size: 10, weight: .semibold))
                    .offset(x: isLinkHovered && !reduceMotion ? 3 : 0)
            }
            .textRole(.control)
            .foregroundStyle(Palette.Signal.accentText)
            .frame(height: 40)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .interactivePointer()
        .hoverState($isLinkHovered)
        .animation(Motion.adaptive(Motion.hoverTravel, reduceMotion: reduceMotion), value: isLinkHovered)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var tallies: [Tally] {
        let summary = InsightsSummary(log: log, range: .allTime, today: today)
        let streak = log.streak(endingOn: today)
        var tallies: [Tally] = []
        if let words = summary.figures.first(where: { $0.format == .compact }) {
            tallies.append(
                Tally(figure: words.figure(words.value) + (words.unit(words.value) ?? ""), value: words.value ?? 0, label: "words in all"))
        }
        tallies.append(Tally(figure: DisplayFormat.count(streak), value: Double(streak), label: streak == 1 ? "day streak" : "days streak"))
        if let speed = summary.figures.first(where: { $0.format == .speed }) {
            tallies.append(Tally(figure: speed.figure(speed.value), value: speed.value ?? 0, label: "wpm average"))
        }
        return tallies
    }
}
