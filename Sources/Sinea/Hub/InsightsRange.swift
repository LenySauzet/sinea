enum InsightsRange: String, CaseIterable, Identifiable {
    case week
    case month
    case year
    case allTime

    var id: Self { self }

    var title: String {
        switch self {
        case .week: "Last 7 Days"
        case .month: "Last 30 Days"
        case .year: "Last 12 Months"
        case .allTime: "All Time"
        }
    }

    var length: Int? {
        switch self {
        case .week: 7
        case .month: 30
        case .year: 365
        case .allTime: nil
        }
    }

    var span: String {
        switch self {
        case .week: "in the last 7 days"
        case .month: "in the last 30 days"
        case .year: "in the last 12 months"
        case .allTime: "in all"
        }
    }

    var previousSpan: String {
        switch self {
        case .week: "the week before"
        case .month: "the month before"
        case .year: "the year before"
        case .allTime: ""
        }
    }

    var wordsLabel: String {
        switch self {
        case .week: "Words this week"
        case .month: "Words this month"
        case .year: "Words this year"
        case .allTime: "Words in all"
        }
    }
}
