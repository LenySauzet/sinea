extension ActivityLog {
    static let daysWrittenMarks: Set<Int> = [7, 30, 100, 365]
    static let bestDayGain = 1.1
    static let bestDayMinimumGain = 200
    static let accurateWeekRate = 0.9
    static let accurateWeekMinimumTracedWords = 100

    public var milestones: [Milestone] {
        let sortedDays = days.keys.sorted()
        guard let firstDay = sortedDays.first else { return [] }
        var found: [Milestone] = []
        var total = 0
        var rungs = 0
        var activeDays = 0
        var best = 0
        var latestBest: Milestone?
        var hasSent = false
        var hasAccurateWeek = false
        for day in sortedDays {
            let dayTotals = self[day]
            if !hasSent, dayTotals.sends > 0 {
                hasSent = true
                found.append(Milestone(day: day, kind: .firstSend))
            }
            if dayTotals.words > 0 {
                total += dayTotals.words
                let ladder = WritingMilestone.ladder(upTo: total)
                if ladder.count > rungs, let rung = ladder.last {
                    rungs = ladder.count
                    found.append(Milestone(day: day, kind: .totalWords(rung, total: total)))
                }
                activeDays += 1
                if Self.daysWrittenMarks.contains(activeDays) {
                    found.append(Milestone(day: day, kind: .daysWritten(activeDays)))
                }
                if best > 0, Double(dayTotals.words) >= Double(best) * Self.bestDayGain, dayTotals.words - best >= Self.bestDayMinimumGain {
                    latestBest = Milestone(day: day, kind: .bestDay(words: dayTotals.words))
                }
                best = max(best, dayTotals.words)
            }
            if !hasAccurateWeek, firstDay.distance(to: day) >= 6 {
                let week = totals(in: day.advanced(by: -6)...day)
                if week.tracedWords >= Self.accurateWeekMinimumTracedWords, let rate = week.firstTryRate, rate >= Self.accurateWeekRate {
                    hasAccurateWeek = true
                    found.append(Milestone(day: day, kind: .accurateWeek))
                }
            }
        }
        if let latestBest { found.append(latestBest) }
        return found.enumerated().sorted { ($0.element.day, $0.offset) > ($1.element.day, $1.offset) }.map(\.element)
    }
}
