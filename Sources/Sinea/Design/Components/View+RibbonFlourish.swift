import SwiftUI

extension View {
    func ribbonFlourish(_ isShown: Bool = true) -> some View {
        background {
            if isShown {
                GeometryReader { proxy in
                    RibbonFlourish()
                        .stroke(
                            Palette.flourish,
                            style: StrokeStyle(lineWidth: max(proxy.size.height * 0.2, 36), lineCap: .round, lineJoin: .round))
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
        }
    }
}
