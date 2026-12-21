import SineaCore
import SwiftUI

struct DepartingText: View {
    private struct Flight {
        var rise: CGFloat = 0
        var blur: CGFloat = 0
        var opacity: Double = 1
        var dissolve: CGFloat = 0
    }

    private nonisolated static let rise = Metrics.draftLineHeight * 1.2
    private nonisolated static let dissolveSpan = Metrics.draftLineHeight * 2.4
    private nonisolated static let edgeBleed: CGFloat = 14

    let text: String
    let horizontalInset: CGFloat
    let bottomInset: CGFloat

    @State private var isLaunched = false

    var body: some View {
        FlowLayout(spaceWidth: Metrics.draftSpaceWidth, lineHeight: Metrics.draftLineHeight) {
            ForEach(DraftSegment.segments(of: text)) { segment in
                switch segment.kind {
                case .lineBreak:
                    Color.clear
                        .frame(width: 0, height: 0)
                        .flowItem(.lineBreak)
                case .word, .mark:
                    Text(segment.text)
                        .flowItem(.inline(spaced: segment.isSpaced))
                }
            }
        }
        .font(.system(size: Metrics.draftFontSize))
        .foregroundStyle(Palette.primaryText)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, Metrics.draftVerticalPadding)
        .fixedSize(horizontal: false, vertical: true)
        .keyframeAnimator(initialValue: Flight(), trigger: isLaunched) { content, flight in
            content
                .blur(radius: flight.blur)
                .opacity(flight.opacity)
                .offset(y: -flight.rise)
                .padding(.horizontal, horizontalInset)
                .padding(.bottom, bottomInset)
                .frame(maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .bottom)
                .mask {
                    VStack(spacing: 0) {
                        LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                            .frame(height: Self.dissolveSpan * flight.dissolve)
                        Color.black
                    }
                    .padding(.bottom, bottomInset)
                    .mask { EdgeFade(width: Self.edgeBleed) }
                }
        } keyframes: { _ in
            KeyframeTrack(\.rise) {
                SpringKeyframe(Self.rise, duration: 0.6, spring: .smooth(duration: 0.6))
            }
            KeyframeTrack(\.blur) {
                CubicKeyframe(6, duration: 0.5)
            }
            KeyframeTrack(\.opacity) {
                LinearKeyframe(0.9, duration: 0.15)
                CubicKeyframe(0, duration: 0.45)
            }
            KeyframeTrack(\.dissolve) {
                CubicKeyframe(1, duration: 0.12)
            }
        }
        .allowsHitTesting(false)
        .onAppear { isLaunched = true }
    }
}

private struct EdgeFade: View {
    let width: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            LinearGradient(colors: [.clear, .black], startPoint: .leading, endPoint: .trailing)
                .frame(width: width)
            Color.black
            LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing)
                .frame(width: width)
        }
    }
}
