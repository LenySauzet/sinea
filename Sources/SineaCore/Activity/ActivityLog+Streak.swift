extension ActivityLog {
    public func streak(endingOn today: Day) -> Int {
        var day = self[today].words > 0 ? today : today.advanced(by: -1)
        var count = 0
        while self[day].words > 0 {
            count += 1
            day = day.advanced(by: -1)
        }
        return count
    }
}
