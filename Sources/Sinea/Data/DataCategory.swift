enum DataCategory: CaseIterable, Identifiable {
    case traces
    case sentTexts
    case learning
    case practice
    case history
    case statistics

    var id: Self { self }

    var title: String {
        switch self {
        case .traces: "Traces and sentences"
        case .sentTexts: "Sent texts, before and after cleanup"
        case .learning: "Learned words"
        case .practice: "Practice recordings"
        case .history: "Recent texts"
        case .statistics: "Statistics and activity"
        }
    }
}
