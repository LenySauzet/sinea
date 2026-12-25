import SwiftUI

nonisolated struct Elevation: Sendable {
    let color: Color
    let radius: CGFloat
    let y: CGFloat

    static let lifted = Elevation(color: .black.opacity(0.12), radius: 8, y: 2)
    static let panel = Elevation(color: Color(light: .black.opacity(0.06), dark: .black.opacity(0.35)), radius: 10, y: 2)
    static let sheet = Elevation(color: Color(light: .black.opacity(0.18), dark: .black.opacity(0.6)), radius: 40, y: 18)
    static let popover = Elevation(color: Color(light: .black.opacity(0.13), dark: .black.opacity(0.5)), radius: 22, y: 10)
    static let tooltip = Elevation(color: .black.opacity(0.4), radius: 10, y: 4)
    static let toast = Elevation(color: .black.opacity(0.45), radius: 16, y: 8)
}
