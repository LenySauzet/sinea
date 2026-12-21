import SwiftUI

extension View {
    func sidebarLabel(_ isCollapsed: Bool) -> some View {
        modifier(SidebarLabel(isCollapsed: isCollapsed))
    }
}
