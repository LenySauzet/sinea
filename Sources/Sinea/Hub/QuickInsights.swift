import SineaCore
import SwiftUI

struct QuickInsights: View {
    let log: ActivityLog
    let today: Day
    let isStacked: Bool
    let seeAll: () -> Void

    var body: some View {
        let cards = cards
        VStack(spacing: 0) {
            if isStacked {
                VStack(spacing: 0) {
                    ForEach(Array(cards.enumerated()), id: \.offset) { index, card in
                        if index > 0 { rule.frame(height: 0.5) }
                        card
                    }
                }
            } else {
                HStack(spacing: 0) {
                    ForEach(Array(cards.enumerated()), id: \.offset) { index, card in
                        if index > 0 { rule.frame(width: 0.5).padding(.vertical, Space.m) }
                        card
                    }
                }
            }
            rule.frame(height: 0.5)
            seeAllRow
        }
        .padding(4)
        .cardSurface()
    }

    private var rule: some View {
        Rectangle().fill(Palette.Line.hairline).padding(.horizontal, isStacked ? 14 : 0)
    }

    private var seeAllRow: some View {
        Button(action: seeAll) {
            HStack(spacing: 6) {
                Text("See All Insights")
                if isStacked { Spacer(minLength: 0) }
                Image(systemName: "arrow.right").font(.system(size: 10, weight: .semibold))
            }
            .textRole(.control)
            .foregroundStyle(Palette.Signal.accentText)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, alignment: isStacked ? .leading : .trailing)
            .frame(height: 38)
            .hoverFill(.row)
        }
        .buttonStyle(.plain)
        .interactivePointer()
        .padding(.top, 4)
    }

    private var cards: [StatCard] {
        let summary = InsightsSummary(log: log, range: .allTime, today: today)
        let streak = log.streak(endingOn: today)
        var cards: [StatCard] = []
        if let words = summary.figures.first(where: { $0.format == .compact }) {
            cards.append(card(words))
        }
        cards.append(
            StatCard(
                DisplayFormat.count(streak), value: Double(streak), unit: streak == 1 ? "day" : "days", label: "current streak",
                basis: streak > 0 ? "Days in a row you wrote with Sinea" : "Write today to start a streak", fill: .row))
        if let speed = summary.figures.first(where: { $0.format == .speed }) {
            cards.append(card(speed))
        }
        return cards
    }

    private func card(_ figure: InsightsFigure) -> StatCard {
        StatCard(
            figure.figure(figure.value), value: figure.value ?? 0, unit: figure.unit(figure.value), label: figure.label,
            basis: figure.basis, fill: .row)
    }
}
