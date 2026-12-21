import SwiftUI

struct SettingsOverlay<Panel: View>: View {
    let presence: Double
    let isPresented: Bool
    let dismiss: () -> Void
    @ViewBuilder let panel: Panel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let size = Metrics.SettingsPanel.fitted(in: proxy.size)
            ZStack {
                Palette.Surface.scrim
                    .contentShape(Rectangle())
                    .onTapGesture(perform: dismiss)
                    .opacity(min(presence, 1))
                    .accessibilityHidden(true)
                panel
                    .frame(width: size.width, height: size.height)
                    .compositingGroup()
                    .scaleEffect(
                        reduceMotion ? 1 : Metrics.SettingsPanel.restingScale + (1 - Metrics.SettingsPanel.restingScale) * presence
                    )
                    .opacity(min(presence, 1))
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .allowsHitTesting(isPresented)
        }
    }
}
