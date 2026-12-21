import SwiftUI

struct SidebarHoverPill: ViewModifier {
    func body(content: Content) -> some View {
        content.backgroundPreferenceValue(SidebarHoverKey.self) { anchor in
            GeometryReader { proxy in
                SidebarHoverHighlight(rect: anchor.map { proxy[$0] })
            }
        }
    }
}
