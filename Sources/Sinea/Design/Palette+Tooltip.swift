import SwiftUI

extension Palette {
    nonisolated enum Tooltip {
        static let fill = Color(hex: 0x23232F)
        static let toastFill = Color(hex: 0x1C1C28)
        static let border = Color.white.opacity(0.1)
        static let ink = Color(hex: 0xF3F2F8)
        static let secondaryInk = Color(hex: 0xAAA8BC)
        static let keyFill = Color.white.opacity(0.08)
        static let separator = Color.white.opacity(0.12)
        static let actionInk = Violet.v300
        static let success = Color(hex: 0x5FD39A)
    }
}
