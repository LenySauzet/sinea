import SwiftUI

final class SilkCache {
    struct Key: Hashable {
        let layer: SilkLayer
        let width: Int
        let height: Int
        let scale: CGFloat

        init(layer: SilkLayer, size: CGSize, displayScale: CGFloat) {
            let bleed = Metrics.Onboarding.silkBleed
            self.layer = layer
            width = Int((size.width + 2 * bleed).rounded())
            height = Int((size.height + 2 * bleed).rounded())
            scale = displayScale * layer.resolution
        }
    }

    static let shared = SilkCache()

    private var images: [Key: CGImage] = [:]

    func prepare(size: CGSize, displayScale: CGFloat) {
        for layer in SilkLayer.allCases {
            _ = image(for: Key(layer: layer, size: size, displayScale: displayScale))
        }
    }

    func image(for key: Key) -> CGImage? {
        if let image = images[key] { return image }
        let size = CGSize(width: key.width, height: key.height)
        let bleed = Metrics.Onboarding.silkBleed
        let renderer = ImageRenderer(
            content: Canvas { context, size in
                SilkPainter(size: size, bleed: bleed).paint(key.layer, in: &context)
            }
            .frame(width: size.width, height: size.height))
        renderer.scale = key.scale
        guard let image = renderer.cgImage else { return nil }
        images[key] = image
        return image
    }
}
