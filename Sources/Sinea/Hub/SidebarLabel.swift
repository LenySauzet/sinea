import SwiftUI

struct SidebarLabel: ViewModifier {
    let isCollapsed: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(isCollapsed ? 0 : 1)
            .allowsHitTesting(!isCollapsed)
            .accessibilityHidden(isCollapsed)
            .animation(animation, value: isCollapsed)
    }

    private var animation: Animation? {
        if reduceMotion { return nil }
        return isCollapsed ? Motion.sidebarLabelsOut : Motion.sidebarLabelsIn
    }
}
