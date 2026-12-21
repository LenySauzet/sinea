extension Array where Element: Equatable {
    public func editDistance(to other: [Element]) -> Int {
        var row = Array<Int>(0...other.count)
        for (i, element) in enumerated() {
            var diagonal = row[0]
            row[0] = i + 1
            for (j, otherElement) in other.enumerated() {
                let above = row[j + 1]
                row[j + 1] = Swift.min(above + 1, row[j] + 1, diagonal + (element == otherElement ? 0 : 1))
                diagonal = above
            }
        }
        return row[other.count]
    }
}
