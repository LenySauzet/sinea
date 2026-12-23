import SwiftUI

struct MenuItem: Identifiable {
    enum Kind {
        case action(() -> Void)
        case submenu([MenuItem])
        case note
        case divider
    }

    let id: String
    var title = ""
    var subtitle: String?
    var systemImage: String?
    var tint: Color?
    var shortcut: KeyboardShortcut?
    var isEnabled = true
    var isChecked = false
    let kind: Kind

    static func divider(_ id: String) -> MenuItem {
        MenuItem(id: id, kind: .divider)
    }
}
