import SwiftUI

struct KeepsakeCard: View {
    private static let underlineDuration = 0.9

    let sentence: FirstSentence
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var underline: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: Space.m) {
            HStack {
                Text("Your first sentence").textRole(.captionStrong).foregroundStyle(Palette.Ink.onWellSecondary)
                Spacer()
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 22, height: 22)
                    .accessibilityHidden(true)
            }
            Text("“\(sentence.sent)”")
                .font(.system(size: 28, weight: .medium))
                .tracking(-0.6)
                .foregroundStyle(Palette.Ink.onWell)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .padding(.bottom, Space.xs)
                .overlay(alignment: .bottomLeading) {
                    GeometryReader { proxy in
                        Capsule(style: .continuous)
                            .fill(LinearGradient(gradient: Palette.trailGradient, startPoint: .leading, endPoint: .trailing))
                            .frame(width: proxy.size.width * underline, height: 2)
                            .frame(maxHeight: .infinity, alignment: .bottom)
                    }
                    .accessibilityHidden(true)
                }
            HStack(spacing: Space.l) {
                if let duration = sentence.durationText {
                    Label(duration, systemImage: "timer")
                }
                Label(sentence.accuracyText, systemImage: "checkmark")
                Spacer(minLength: Space.s)
                Text(sentence.date.formatted(.dateTime.day().month(.wide).year()))
            }
            .textRole(.caption)
            .foregroundStyle(Palette.Ink.onWellSecondary)
            .lineLimit(1)
        }
        .padding(Space.xl)
        .background(RoundedRectangle(cornerRadius: Radius.stage, style: .continuous).fill(Palette.Surface.well))
        .overlay(RoundedRectangle(cornerRadius: Radius.stage, style: .continuous).strokeBorder(Palette.surfaceStroke, lineWidth: 1))
        .environment(\.colorScheme, .dark)
        .accessibilityElement(children: .combine)
        .onAppear {
            if reduceMotion {
                underline = 1
            } else {
                withAnimation(.easeOut(duration: Self.underlineDuration).delay(0.2)) { underline = 1 }
            }
        }
    }
}
