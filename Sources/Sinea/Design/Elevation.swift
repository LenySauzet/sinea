import SwiftUI

nonisolated struct Elevation: Sendable {
    let color: Color
    let radius: CGFloat
    let y: CGFloat

    static let lifted = Elevation(color: .black.opacity(0.12), radius: 8, y: 2)
}
