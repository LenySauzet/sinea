import SineaCore

extension WritingMilestone {
    var comparison: String {
        switch self {
        case .bookPages: "about three book pages"
        case .magazineArticle: "about the length of a long magazine article"
        case .shortStory: "about the length of a short story"
        case .shortNovel: "about the length of a short novel"
        case .novels(1): "about the length of a novel"
        case .novels(let count): "about the length of \(count) novels"
        }
    }
}
