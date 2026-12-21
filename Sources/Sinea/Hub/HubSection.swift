import SwiftUI

enum HubSection: String, CaseIterable, Identifiable {
    case progress
    case practice
    case dictionary
    case textShortcuts
    case gestures

    static let groups: [(title: String, sections: [HubSection])] = [
        ("Writing", [.progress, .practice]),
        ("Words", [.dictionary, .textShortcuts]),
        ("Learn", [.gestures]),
    ]

    var id: Self { self }

    var title: String {
        switch self {
        case .progress: "Progress"
        case .practice: "Practice"
        case .dictionary: "Dictionary"
        case .textShortcuts: "Text Shortcuts"
        case .gestures: "Gestures"
        }
    }

    var symbol: String {
        switch self {
        case .progress: Symbol.progress
        case .practice: Symbol.practice
        case .dictionary: Symbol.dictionary
        case .textShortcuts: Symbol.shortcuts
        case .gestures: Symbol.gestures
        }
    }

    var mood: Mood {
        switch self {
        case .progress: .dawn
        case .practice: .ember
        case .dictionary, .textShortcuts: .tide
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
