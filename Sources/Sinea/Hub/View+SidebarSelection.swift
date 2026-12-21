import SwiftUI

extension View {
    func sidebarSelectionSource(_ isSelected: Bool) -> some View {
        anchorPreference(key: SidebarSelectionKey.self, value: .bounds) { isSelected ? $0 : nil }
    }

    func sidebarSelectionPill() -> some View {
        modifier(SidebarSelectionPill())
    }
}
