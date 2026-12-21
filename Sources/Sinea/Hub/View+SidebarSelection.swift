import SwiftUI

extension View {
    func sidebarSelectionSource(_ isSelected: Bool) -> some View {
        anchorPreference(key: SidebarSelectionKey.self, value: .bounds) { isSelected ? $0 : nil }
    }

    func sidebarSelectionPill(width: CGFloat? = nil) -> some View {
        modifier(SidebarSelectionPill(width: width))
    }
}
