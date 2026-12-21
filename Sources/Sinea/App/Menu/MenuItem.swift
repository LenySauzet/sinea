import SwiftUI

struct MenuItem: Identifiable {
    enum Kind {
        case action(() -> Void)
        case toggle(isOn: Bool, () -> Void)
        case submenu([MenuItem])
        case note
        case divider
    }

    let id: String
    var title = ""
    var systemImage: String?
    var tint: Color?
    var shortcut: KeyboardShortcut?
    var isEnabled = true
    let kind: Kind

    static func divider(_ id: String) -> MenuItem {
        MenuItem(id: id, kind: .divider)
    }
}
