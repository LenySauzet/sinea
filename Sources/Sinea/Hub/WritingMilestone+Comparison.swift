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

    var shortComparison: String {
        switch self {
        case .bookPages: "About three book pages."
        case .magazineArticle: "A long magazine article."
        case .shortStory: "About a short story."
        case .shortNovel: "About a short novel."
        case .novels(1): "About a whole novel."
        case .novels(let count): "About \(count) novels."
        }
    }
}
