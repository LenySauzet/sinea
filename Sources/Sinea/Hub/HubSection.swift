import SwiftUI

enum HubSection: String, CaseIterable, Identifiable {
    case home
    case insights
    case practice
    case dictionary
    case snippets
    case gestures

    static let groups: [(title: String, sections: [HubSection])] = [
        ("Writing", [.home, .insights, .practice]),
        ("Words", [.dictionary, .snippets]),
        ("Learn", [.gestures]),
    ]

    var id: Self { self }

    var title: String {
        switch self {
        case .home: "Home"
        case .insights: "Insights"
        case .practice: "Practice"
        case .dictionary: "Dictionary"
        case .snippets: "Snippets"
        case .gestures: "Gestures"
        }
    }

    var symbol: String {
        switch self {
        case .home: Symbol.home
        case .insights: Symbol.insights
        case .practice: Symbol.practice
        case .dictionary: Symbol.dictionary
        case .snippets: Symbol.snippets
        case .gestures: Symbol.gestures
        }
    }

    var mood: Mood {
        switch self {
        case .home: .ink
        case .insights: .dawn
        case .practice: .ember
        case .dictionary, .snippets: .tide
        case .gestures: .dusk
        }
    }

    var number: Int {
        (Self.allCases.firstIndex(of: self) ?? 0) + 1
    }

    var keyEquivalent: KeyEquivalent {
        KeyEquivalent(Character(String(number)))
    }

    var previous: HubSection? {
        number > 1 ? Self.allCases[number - 2] : nil
    }

    var next: HubSection? {
        number < Self.allCases.count ? Self.allCases[number] : nil
    }
}
