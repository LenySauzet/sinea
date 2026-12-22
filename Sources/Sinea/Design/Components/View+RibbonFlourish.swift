import SwiftUI

extension View {
    func ribbonFlourish(_ isShown: Bool = true) -> some View {
        background {
            if isShown {
                GeometryReader { proxy in
                    RibbonFlourish()
                        .stroke(
                            Palette.flourish,
                            style: StrokeStyle(
                                lineWidth: RibbonFlourish.span(in: proxy.size) * RibbonFlourish.weight, lineCap: .round,
                                lineJoin: .round))
                }
                .opacity(Palette.flourishOpacity)
                .compositingGroup()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
        }
    }
}
