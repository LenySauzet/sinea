import SineaCore
import SwiftUI

struct ActivityGridView: View {
    let log: ActivityLog
    let today: Day
    let weeks: Int
    var firstWeekday = Calendar.current.firstWeekday

    private let cell = Metrics.Hub.activityCell
    private let columnGap = Metrics.Hub.activityColumnGap
    private let rowGap = Metrics.Hub.activityRowGap
    private let labelWidth: CGFloat = 30

    var body: some View {
        let grid = log.grid(endingOn: today, weeks: weeks, firstWeekday: firstWeekday)
        VStack(alignment: .leading, spacing: 6) {
            monthLabels(grid).padding(.leading, labelWidth)
            HStack(alignment: .top, spacing: 0) {
                weekdayLabels
                HStack(alignment: .top, spacing: columnGap) {
                    ForEach(Array(grid.weeks.enumerated()), id: \.offset) { _, week in
                        VStack(spacing: rowGap) {
                            ForEach(week, id: \.day) { day in
                                square(day)
                            }
                        }
                    }
                }
            }
        }
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenSummary(grid))
    }

    private var weekdayLabels: some View {
        VStack(alignment: .leading, spacing: rowGap) {
            ForEach(0..<7, id: \.self) { row in
                Text(row.isMultiple(of: 2) && row < 6 ? DisplayFormat.weekday((firstWeekday - 1 + row) % 7 + 1) : "")
                    .font(.system(size: 10))
                    .foregroundStyle(Palette.Ink.tertiary)
                    .frame(height: cell)
            }
        }
        .frame(width: labelWidth, alignment: .leading)
        .accessibilityHidden(true)
    }

    private func monthLabels(_ grid: ActivityGrid) -> some View {
        ZStack(alignment: .leading) {
            ForEach(monthStarts(grid), id: \.week) { start in
                Text(DisplayFormat.monthName(start.month))
                    .font(.system(size: 10.5))
                    .foregroundStyle(Palette.Ink.tertiary)
                    .fixedSize()
                    .offset(x: CGFloat(start.week) * (cell + columnGap))
            }
        }
        .frame(height: 14, alignment: .leading)
        .accessibilityHidden(true)
    }

    private func monthStarts(_ grid: ActivityGrid) -> [(week: Int, month: Int)] {
        grid.weeks.enumerated().compactMap { index, week in
            guard let first = week.first, index < grid.weeks.count - 2 else { return nil }
            let month = first.day.components.month
            let previous = index > 0 ? grid.weeks[index - 1].first?.day.components.month : nil
            guard index == 0 ? first.day.components.day <= 7 : previous != month else { return nil }
            return (index, month)
        }
    }

    private func square(_ day: ActivityGrid.Cell) -> some View {
        let shape = RoundedRectangle(cornerRadius: 3.5, style: .continuous)
        return
            shape
            .fill(Palette.Activity.levels[day.level])
            .overlay {
                if day.level == Palette.Activity.levels.count - 1 {
                    shape.strokeBorder(.white.opacity(0.18), lineWidth: 0.5)
                }
            }
            .frame(width: cell, height: cell)
            .overlay {
                if day.day == today {
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .strokeBorder(Palette.Ink.primary, lineWidth: 1.2)
                        .padding(-2)
                }
            }
            .contentShape(Rectangle())
            .richTooltip(tooltip(day))
    }

    private func tooltip(_ day: ActivityGrid.Cell) -> String {
        let (_, month, date) = day.day.components
        var parts = ["\(DisplayFormat.weekday(day.day.weekday)) \(date) \(DisplayFormat.monthName(month))", DisplayFormat.words(day.words)]
        if let rate = log[day.day].firstTryRate { parts.append(DisplayFormat.percent(rate)) }
        return parts.joined(separator: " · ")
    }

    private func spokenSummary(_ grid: ActivityGrid) -> String {
        let cells = grid.weeks.joined().filter { $0.words > 0 }
        guard let most = cells.max(by: { $0.words < $1.words }) else { return "Activity, last \(weeks) weeks: no writing yet." }
        return
            "Activity, last \(weeks) weeks: wrote on \(cells.count) days, most on \(DisplayFormat.longDay(most.day)), \(DisplayFormat.words(most.words))."
    }
}
