import SineaCore
import SwiftUI

struct QuickInsights: View {
    let log: ActivityLog
    let today: Day
    let isStacked: Bool
    let seeAll: () -> Void

    var body: some View {
        VStack(alignment: isStacked ? .leading : .trailing, spacing: Space.m) {
            if isStacked {
                VStack(spacing: Space.m) { cards }
            } else {
                HStack(spacing: Space.m) { cards }
            }
            Button(action: seeAll) {
                HStack(spacing: 5) {
                    Text("See All Insights")
                    Image(systemName: "arrow.right").font(.system(size: 10, weight: .semibold))
                }
            }
            .buttonStyle(.pill(.quiet, size: .small))
        }
    }

    @ViewBuilder
    private var cards: some View {
        let summary = InsightsSummary(log: log, range: .allTime, today: today)
        let streak = log.streak(endingOn: today)
        if let words = summary.figures.first(where: { $0.format == .compact }) {
            card(words)
        }
        StatCard(
            DisplayFormat.count(streak), value: Double(streak), unit: streak == 1 ? "day" : "days", label: "current streak",
            basis: streak > 0 ? "Days in a row you wrote with Sinea" : "Write today to start a streak")
        if let speed = summary.figures.first(where: { $0.format == .speed }) {
            card(speed)
        }
    }

    private func card(_ figure: InsightsFigure) -> some View {
        StatCard(
            figure.figure(figure.value), value: figure.value ?? 0, unit: figure.unit(figure.value), label: figure.label, basis: figure.basis
        )
    }
}
