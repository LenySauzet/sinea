import SwiftUI

struct ExposurePlate: View {
    let mood: Mood
    var motif = Motif.silk
    var ribbons = 46
    @State private var image: CGImage?
    @Environment(\.displayScale) private var displayScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let key = key(for: proxy.size)
            ZStack {
                mood.ground
                if let image = ExposureCache.shared.cached(key) ?? image {
                    Image(decorative: image, scale: CGFloat(key.scale))
                        .resizable()
                        .transition(.opacity.animation(reduceMotion ? nil : Motion.plateFade))
                }
            }
            .task(id: key) {
                guard key.width > 0, key.height > 0, ExposureCache.shared.cached(key) == nil else { return }
                image = await ExposureCache.shared.image(for: key)
            }
        }
        .accessibilityHidden(true)
    }

    private func key(for size: CGSize) -> ExposureCache.Key {
        ExposureCache.Key(
            mood: mood, motif: motif, width: Int(size.width.rounded()), height: Int(size.height.rounded()),
            scale: Int(displayScale.rounded(.up)),
            ribbons: ribbons)
    }
}
