import SwiftUI

struct Banner: View {
    struct Action {
        let title: String
        let perform: () -> Void
    }

    static let height: CGFloat = 176

    let plate: Plate
    let headline: String
    let message: String
    var chips: [String] = []
    var action: Action?
    var bundle = Bundle.main
    @State private var photo: CGImage?
    @State private var isPhotoUnreadable = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
        ZStack(alignment: .bottomLeading) {
            backdrop
            LinearGradient(colors: [.black.opacity(scrimOpacity), .black.opacity(scrimFloor)], startPoint: .leading, endPoint: .trailing)
            VStack(alignment: .leading, spacing: Space.s) {
                AccentedText(headline, role: .banner, color: .white)
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .textRole(.body)
                    .foregroundStyle(.white.opacity(0.78))
                    .fixedSize(horizontal: false, vertical: true)
                if !chips.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(chips, id: \.self) { chip in
                            Text(chip)
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(.white.opacity(0.88))
                                .lineLimit(1)
                                .padding(.horizontal, 9)
                                .frame(height: 22)
                                .background(Capsule(style: .continuous).fill(.white.opacity(0.12)))
                                .overlay(Capsule(style: .continuous).strokeBorder(.white.opacity(0.14), lineWidth: 0.5))
                        }
                    }
                    .padding(.top, 2)
                }
                if let action {
                    Button(action.title, action: action.perform)
                        .buttonStyle(.pill(.onArt, size: .small))
                        .padding(.top, 6)
                }
            }
            .padding(Space.xl)
        }
        .frame(height: Self.height)
        .clipShape(shape)
        .overlay(shape.strokeBorder(.white.opacity(0.1), lineWidth: 0.5))
        .environment(\.colorScheme, .dark)
        .accessibilityElement(children: .contain)
        .transition(reduceMotion ? .opacity : .scale(scale: 0.98, anchor: .top).combined(with: .opacity))
    }

    @ViewBuilder
    private var backdrop: some View {
        if let url = plate.photoURL(in: bundle), !isPhotoUnreadable, !ExposureCache.shared.isUnreadable(url) {
            ZStack {
                plate.mood.ground
                if let photo = ExposureCache.shared.cachedPhoto(url) ?? photo {
                    Color.clear
                        .overlay {
                            Image(decorative: photo, scale: 1)
                                .resizable()
                                .scaledToFill()
                        }
                        .clipped()
                        .transition(.opacity.animation(reduceMotion ? nil : Motion.plateFade))
                }
            }
            .task(id: url) {
                guard ExposureCache.shared.cachedPhoto(url) == nil else { return }
                let loaded = await ExposureCache.shared.photo(at: url)
                if loaded == nil { isPhotoUnreadable = true } else { photo = loaded }
            }
        } else {
            ExposurePlate(mood: plate.mood, motif: plate.motif)
        }
    }

    private var scrimOpacity: Double {
        reduceTransparency || contrast == .increased ? 0.7 : 0.45
    }

    private var scrimFloor: Double {
        reduceTransparency || contrast == .increased ? 0.25 : 0
    }
}
