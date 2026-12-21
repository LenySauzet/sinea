import SwiftUI

struct SidebarSelectionPill: ViewModifier {
    var width: CGFloat?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.backgroundPreferenceValue(SidebarSelectionKey.self) { anchor in
            GeometryReader { proxy in
                if let anchor {
                    let rect = proxy[anchor]
                    SidebarSelection()
                        .frame(width: width ?? rect.width, height: rect.height)
                        .offset(x: rect.minX, y: rect.minY)
                        .animation(reduceMotion ? nil : Motion.selection, value: rect)
                }
            }
        }
    }
}
