import SwiftUI

struct SidebarToggle: View {
    let isCollapsed: Bool
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            Image(systemName: "sidebar.left")
                .font(.system(size: 13, weight: .regular))
        }
        .buttonStyle(.icon(.inline))
        .richTooltip(title, keys: ["⌃", "⌘", "S"], alignment: .bottom)
        .accessibilityLabel(title)
    }

    private var title: String {
        isCollapsed ? "Show Sidebar" : "Hide Sidebar"
    }
}
