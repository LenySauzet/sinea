import AppKit
import SwiftUI

nonisolated extension Font {
    static let displayRegularName = "InstrumentSerif-Regular"
    static let displayItalicName = "InstrumentSerif-Italic"

    static func display(_ size: CGFloat) -> Font {
        serif(displayRegularName, size: size, italic: false)
    }

    static func displayItalic(_ size: CGFloat) -> Font {
        serif(displayItalicName, size: size, italic: true)
    }

    private static func serif(_ name: String, size: CGFloat, italic: Bool) -> Font {
        if NSFont(name: name, size: size) != nil { return .custom(name, fixedSize: size) }
        let fallback = Font.system(size: size, weight: .regular, design: .serif)
        return italic ? fallback.italic() : fallback
    }
}
