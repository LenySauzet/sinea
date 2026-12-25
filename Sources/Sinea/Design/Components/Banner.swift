import SwiftUI

struct Banner: View {
    struct Action {
        let title: String
        let perform: () -> Void
    }

    static let height: CGFloat = 176
    static let textWidth: CGFloat = 480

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
            scrim
            VStack(alignment: .leading, spacing: Space.s) {
                AccentedText(headline, role: .banner, color: .white)
                    .shadow(color: textShadow, radius: 10)
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .textRole(.body)
                    .foregroundStyle(.white.opacity(0.8))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .shadow(color: textShadow, radius: 8)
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
            .frame(maxWidth: Self.textWidth, alignment: .leading)
            .padding(Space.xl)
        }
        .frame(height: Self.height)
        .clipShape(shape)
        .overlay(shape.strokeBorder(.white.opacity(0.1), lineWidth: 0.5))
        .environment(\.colorScheme, .dark)
        .accessibilityElement(children: .contain)
        .transition(reduceMotion ? .opacity : .scale(scale: 0.98, anchor: .top).combined(with: .opacity))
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
            .task(id: url) {
                guard ExposureCache.shared.cachedPhoto(url) == nil else { return }
                let loaded = await ExposureCache.shared.photo(at: url)
                if loaded == nil { isPhotoUnreadable = true } else { photo = loaded }
            }
        } else {
            ExposurePlate(mood: plate.mood, motif: plate.motif)
        }
    }

    @ViewBuilder
    private var scrim: some View {
        if photoURL != nil {
            ZStack(alignment: .leading) {
                Color.black.opacity(scrimFloor + 0.12)
                LinearGradient(
                    stops: [
                        .init(color: .black.opacity(scrimOpacity + 0.17), location: 0),
                        .init(color: .black.opacity(scrimOpacity + 0.05), location: 0.5),
                        .init(color: .clear, location: 1),
                    ], startPoint: .leading, endPoint: .trailing
                )
                .frame(maxWidth: Self.textWidth + Space.xl * 3)
            }
        } else {
            LinearGradient(colors: [.black.opacity(scrimOpacity), .black.opacity(scrimFloor)], startPoint: .leading, endPoint: .trailing)
        }
    }

    private var textShadow: Color {
        .black.opacity(photoURL == nil ? 0 : 0.4)
    }

    private var scrimOpacity: Double {
        reduceTransparency || contrast == .increased ? 0.7 : 0.45
    }

    private var scrimFloor: Double {
        reduceTransparency || contrast == .increased ? 0.25 : 0
    }
}
