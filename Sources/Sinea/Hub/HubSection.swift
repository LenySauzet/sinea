import SwiftUI

enum HubSection: String, CaseIterable, Identifiable {
    case progress
    case practice
    case dictionary
    case textShortcuts
    case gestures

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

    var number: Int {
        (Self.allCases.firstIndex(of: self) ?? 0) + 1
    }

    var keyEquivalent: KeyEquivalent {
        KeyEquivalent(Character(String(number)))
    }
}
