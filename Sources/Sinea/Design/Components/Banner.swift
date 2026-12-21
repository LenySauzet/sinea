import SwiftUI

struct Banner: View {
    struct Action {
        let title: String
        let perform: () -> Void
    }

    static let height: CGFloat = 176

    let mood: Mood
    let headline: String
    let message: String
    var chips: [String] = []
    var action: Action?
    var dismiss: (() -> Void)?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
        ZStack(alignment: .bottomLeading) {
            ExposurePlate(mood: mood)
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
            .padding(.trailing, Space.xxl)
        }
        .frame(height: Self.height)
        .clipShape(shape)
        .overlay(shape.strokeBorder(.white.opacity(0.1), lineWidth: 0.5))
        .overlay(alignment: .topTrailing) {
            if let dismiss {
                Button {
                    withAnimation(Motion.adaptive(Motion.dismiss, reduceMotion: reduceMotion), dismiss)
                } label: {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.icon(.onArt))
                .accessibilityLabel("Dismiss")
                .padding(Space.m)
            }
        }
        .environment(\.colorScheme, .dark)
        .accessibilityElement(children: .contain)
        .transition(reduceMotion ? .opacity : .scale(scale: 0.98, anchor: .top).combined(with: .opacity))
    }

    private var scrimOpacity: Double {
        reduceTransparency || contrast == .increased ? 0.7 : 0.45
    }

    private var scrimFloor: Double {
        reduceTransparency || contrast == .increased ? 0.25 : 0
    }
}
