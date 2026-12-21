import SwiftUI

final class SilkCache {
    struct Key: Hashable {
        let layer: SilkLayer
        let width: Int
        let height: Int
        let scale: CGFloat
    }

    static let shared = SilkCache()

    private var images: [Key: CGImage] = [:]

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
        let image = renderer.cgImage
        images[key] = image
        return image
    }
}
