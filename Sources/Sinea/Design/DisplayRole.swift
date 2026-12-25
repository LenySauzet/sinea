import SwiftUI

nonisolated struct DisplayRole: Sendable {
    let size: CGFloat
    var tracking: CGFloat = 0
    var italic = false

    var font: Font {
        italic ? .displayItalic(size) : .display(size)
    }

    var accentFont: Font {
        .displayItalic(size)
    }

    static let hero = DisplayRole(size: 58, tracking: -0.6)
    static let step = DisplayRole(size: 40, tracking: -0.4)
    static let page = DisplayRole(size: 34, tracking: -0.4)
    static let panel = DisplayRole(size: 30, tracking: -0.3)
    static let banner = DisplayRole(size: 32, tracking: -0.4)
    static let figure = DisplayRole(size: 50)
    static let unit = DisplayRole(size: 24, italic: true)
    static let tally = DisplayRole(size: 30, tracking: -0.3)
    static let card = DisplayRole(size: 26, tracking: -0.3)
    static let wordmark = DisplayRole(size: 24)
    static let popover = DisplayRole(size: 22, tracking: -0.2)
    static let notice = DisplayRole(size: 17, tracking: -0.1)
    static let quote = DisplayRole(size: 18, italic: true)
    static let sidebarCard = DisplayRole(size: 19, tracking: -0.2)
}
