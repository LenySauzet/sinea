import SwiftUI

nonisolated struct TextRole: Sendable {
    let size: CGFloat
    let weight: Font.Weight
    var tracking: CGFloat = 0
    var lineSpacing: CGFloat = 0
    var monospaced = false
    var numeric = false

    var font: Font {
        let base = Font.system(size: size, weight: weight, design: monospaced ? .monospaced : .default)
        return numeric ? base.monospacedDigit() : base
    }

    static let page = TextRole(size: 26, weight: .semibold, tracking: -0.6)
    static let title = TextRole(size: 20, weight: .semibold, tracking: -0.3)
    static let figure = TextRole(size: 20, weight: .medium, tracking: -0.3, numeric: true)
    static let bodyLarge = TextRole(size: 15, weight: .regular, tracking: -0.1, lineSpacing: 4)
    static let body = TextRole(size: 13, weight: .regular, lineSpacing: 3)
    static let control = TextRole(size: 13, weight: .medium)
    static let headline = TextRole(size: 13, weight: .semibold)
    static let callout = TextRole(size: 12.5, weight: .regular, lineSpacing: 2)
    static let label = TextRole(size: 11, weight: .semibold)
    static let overline = TextRole(size: 10.5, weight: .semibold, tracking: 0.9)
    static let sectionTitle = TextRole(size: 12, weight: .semibold)
    static let caption = TextRole(size: 11.5, weight: .regular, numeric: true)
    static let captionStrong = TextRole(size: 11.5, weight: .medium, numeric: true)
    static let tooltip = TextRole(size: 11.5, weight: .medium, numeric: true)
    static let keycap = TextRole(size: 11, weight: .medium)
    static let literal = TextRole(size: 12, weight: .regular, monospaced: true)
}
