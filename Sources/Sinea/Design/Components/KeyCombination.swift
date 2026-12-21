import SwiftUI

struct KeyCombination: View {
    private static let spokenNames = ["⌘": "Command", "⌥": "Option", "⇧": "Shift", "⌃": "Control"]

    let keys: [String]

    init(_ keys: [String]) {
        self.keys = keys
    }

    init(_ shortcut: Shortcut?) {
        keys = shortcut?.keys ?? []
    }

    var body: some View {
        HStack(spacing: 3) {
            ForEach(Array(keys.enumerated()), id: \.offset) { _, key in
                KeyChip(key)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(keys.map(Self.spokenName).joined(separator: " "))
    }

    static func spokenName(_ key: String) -> String {
        spokenNames[key] ?? key
    }
}
