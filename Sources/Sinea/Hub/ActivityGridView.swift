import SineaCore
import SwiftUI

struct ActivityGridView: View {
    static let weekCount = 26

    let log: ActivityLog
    let today: Day
    var firstWeekday = Calendar.current.firstWeekday

    private let cell = Metrics.Hub.activityCell
    private let gap = Metrics.Hub.activityGap

    var body: some View {
        let grid = log.grid(endingOn: today, weeks: Self.weekCount, firstWeekday: firstWeekday)
        VStack(alignment: .leading, spacing: Space.m) {
            HStack(alignment: .top, spacing: 6) {
                weekdayLabels
                VStack(alignment: .leading, spacing: gap) {
                    monthLabels(grid)
                    HStack(alignment: .top, spacing: gap) {
                        ForEach(Array(grid.weeks.enumerated()), id: \.offset) { _, week in
                            VStack(spacing: gap) {
                                ForEach(week, id: \.day) { day in
                                    square(day)
                                }
                            }
                        }
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spokenSummary(grid))
            HStack(alignment: .firstTextBaseline, spacing: Space.xl) {
                Text("Any day you write counts. A break resets nothing.")
                    .textRole(.caption)
                    .foregroundStyle(Palette.Ink.tertiary)
                legend
            }
        }
    }

    private var weekdayLabels: some View {
        VStack(alignment: .trailing, spacing: gap) {
            Color.clear.frame(width: 1, height: 14)
            ForEach(0..<7, id: \.self) { row in
                Text(row.isMultiple(of: 2) && row < 6 ? DisplayFormat.weekday((firstWeekday - 1 + row) % 7 + 1) : "")
                    .font(.system(size: 9))
                    .foregroundStyle(Palette.Ink.tertiary)
                    .frame(height: cell)
            }
        }
        .accessibilityHidden(true)
    }

    private func monthLabels(_ grid: ActivityGrid) -> some View {
        ZStack(alignment: .leading) {
            ForEach(monthStarts(grid), id: \.week) { start in
                Text(DisplayFormat.monthName(start.month))
                    .font(.system(size: 9))
                    .foregroundStyle(Palette.Ink.tertiary)
                    .offset(x: CGFloat(start.week) * (cell + gap))
            }
        }
        .frame(height: 14, alignment: .leading)
        .accessibilityHidden(true)
    }

    private func monthStarts(_ grid: ActivityGrid) -> [(week: Int, month: Int)] {
        grid.weeks.enumerated().compactMap { index, week in
            guard let first = week.first else { return nil }
            let month = first.day.components.month
            let previous = index > 0 ? grid.weeks[index - 1].first?.day.components.month : nil
            guard index == 0 ? first.day.components.day <= 7 : previous != month else { return nil }
            return (index, month)
        }
    }

    private func square(_ day: ActivityGrid.Cell) -> some View {
        RoundedRectangle(cornerRadius: Radius.grid, style: .continuous)
            .fill(Palette.Activity.levels[day.level])
            .frame(width: cell, height: cell)
            .overlay {
                if day.day == today {
                    RoundedRectangle(cornerRadius: Radius.grid + 2, style: .continuous)
                        .strokeBorder(Palette.Ink.primary, lineWidth: 1)
                        .padding(-2)
                }
            }
            .help(tooltip(day))
    }

    private func tooltip(_ day: ActivityGrid.Cell) -> String {
        let (_, month, date) = day.day.components
        var parts = ["\(DisplayFormat.weekday(day.day.weekday)) \(date) \(DisplayFormat.monthName(month))", DisplayFormat.words(day.words)]
        if let rate = log[day.day].firstTryRate { parts.append("\(DisplayFormat.percent(rate)) first try") }
        return parts.joined(separator: " · ")
    }

    private func spokenSummary(_ grid: ActivityGrid) -> String {
        let cells = grid.weeks.joined().filter { $0.words > 0 }
        guard let most = cells.max(by: { $0.words < $1.words }) else { return "Activity, last 26 weeks: no writing yet." }
        return "Activity, last 26 weeks: wrote on \(cells.count) days, most on \(DisplayFormat.longDay(most.day))."
    }

    private var legend: some View {
        HStack(spacing: Space.xs) {
            Text("Less").textRole(.caption).foregroundStyle(Palette.Ink.tertiary)
            ForEach(Palette.Activity.levels.indices, id: \.self) { level in
                RoundedRectangle(cornerRadius: Radius.grid, style: .continuous)
                    .fill(Palette.Activity.levels[level])
                    .frame(width: 9, height: 9)
            }
            Text("More").textRole(.caption).foregroundStyle(Palette.Ink.tertiary)
        }
        .accessibilityHidden(true)
    }
}
