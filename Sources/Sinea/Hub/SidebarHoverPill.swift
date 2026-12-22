import SwiftUI

struct SidebarHoverPill: ViewModifier {
    let fill: Color

    func body(content: Content) -> some View {
        content.backgroundPreferenceValue(SidebarHoverKey.self) { anchor in
            GeometryReader { proxy in
                SidebarHoverHighlight(rect: anchor.map { proxy[$0] }, fill: fill)
            }
        }
    }
}
