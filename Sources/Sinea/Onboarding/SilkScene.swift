import SwiftUI

struct SilkScene: View {
    let time: Double
    let depth: Double
    @Environment(\.displayScale) private var displayScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(SilkLayer.allCases, id: \.self) { layer in
                    plate(layer, size: proxy.size)
                }
                if let grain = FilmGrain.tile {
                    Image(decorative: grain, scale: 2)
                        .resizable(resizingMode: .tile)
                        .blendMode(.overlay)
                        .opacity(Metrics.Onboarding.silkGrain)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .clipped()
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func plate(_ layer: SilkLayer, size: CGSize) -> some View {
        let bleed = Metrics.Onboarding.silkBleed
        let scale = displayScale * layer.resolution
        let key = SilkCache.Key(
            layer: layer, width: Int((size.width + 2 * bleed).rounded()), height: Int((size.height + 2 * bleed).rounded()), scale: scale)
        if size.width > 0, size.height > 0, let image = SilkCache.shared.image(for: key) {
            Image(decorative: image, scale: scale)
                .resizable()
                .frame(width: CGFloat(key.width), height: CGFloat(key.height))
                .offset(layer.drift(at: time))
                .animation(reduceMotion ? nil : Motion.scene) { plate in
                    plate.offset(layer.shift(for: reduceMotion ? 2.5 : depth))
                }
                .opacity(layer.brightness(at: time))
        }
    }
}
