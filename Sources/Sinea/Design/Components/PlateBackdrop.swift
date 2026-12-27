import SwiftUI

struct PlateBackdrop<Overlay: View>: View {
    let plate: Plate
    var ribbons = 46
    @ViewBuilder let overlay: (_ isPhoto: Bool) -> Overlay
    @State private var photo: CGImage?
    @State private var isPhotoUnreadable = false
    @Environment(\.plateBundle) private var bundle
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            backdrop
            overlay(photoURL != nil)
        }
    }

    private var photoURL: URL? {
        guard let url = plate.photoURL(in: bundle), !isPhotoUnreadable, !ExposureCache.shared.isUnreadable(url) else { return nil }
        return url
    }

    @ViewBuilder
    private var backdrop: some View {
        if let url = photoURL {
            ZStack {
                plate.mood.ground
                if let photo = ExposureCache.shared.cachedPhoto(url) ?? photo {
                    Color.clear
                        .overlay(alignment: .trailing) {
                            Image(decorative: photo, scale: 1)
                                .resizable()
                                .scaledToFill()
                        }
                        .clipped()
                        .transition(.opacity.animation(reduceMotion ? nil : Motion.plateFade))
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .task(id: url) {
                guard ExposureCache.shared.cachedPhoto(url) == nil else { return }
                let loaded = await ExposureCache.shared.photo(at: url)
                if loaded == nil { isPhotoUnreadable = true } else { photo = loaded }
            }
        } else {
            ExposurePlate(mood: plate.mood, motif: plate.motif, ribbons: ribbons)
                .allowsHitTesting(false)
        }
    }
}
