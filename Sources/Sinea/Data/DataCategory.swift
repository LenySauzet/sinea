enum DataCategory: CaseIterable, Identifiable {
    case learning
    case recordings
    case history
    case statistics

    var id: Self { self }

    var title: String {
        switch self {
        case .learning: "Learned words and traces"
        case .recordings: "Recordings"
        case .history: "Insert Again history"
        case .statistics: "Statistics"
        }
    }

    var detail: String {
        switch self {
        case .learning: "Words you use often, the words that follow them, and how you trace them. Sinea uses them to read you better."
        case .recordings:
            "Every traced word and sentence, the texts you sent before and after clean-up, and the phrases from Record Phrases."
        case .history: "The last texts you inserted, offered again in the menu."
        case .statistics: "Speed, accuracy and daily activity. Only counts, never text."
        }
    }
}
