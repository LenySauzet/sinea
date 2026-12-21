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
                        .keyframeAnimator(initialValue: 1.0, trigger: reduceMotion ? 0 : rect.minY) { pill, scale in
                            pill.scaleEffect(scale)
                        } keyframes: { _ in
                            CubicKeyframe(Motion.selectionDip, duration: Motion.selectionDipDown)
                            SpringKeyframe(1, duration: Motion.selectionDipUp, spring: .smooth)
                        }
                        .offset(x: rect.minX, y: rect.minY)
                        .animation(reduceMotion ? nil : Motion.selection, value: rect)
                }
            }
        }
    }
}
