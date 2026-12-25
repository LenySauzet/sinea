import SwiftUI

struct InboxCaughtUp: View {
    var body: some View {
        VStack(spacing: 0) {
            illustration
                .padding(.bottom, Space.xl - Space.xxs)
            Text("You’re all caught up")
                .font(.system(size: 15, weight: .semibold))
                .tracking(-0.1)
                .foregroundStyle(Palette.Ink.primary)
                .padding(.bottom, Space.xs + 2)
            Text("Sinea will let you know when something new happens.")
                .textRole(.callout)
                .foregroundStyle(Palette.Ink.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Space.xxl)
        .padding(.bottom, Space.l)
        .accessibilityElement(children: .combine)
    }

    private var illustration: some View {
        let size = Metrics.Inbox.illustration
        let tile = RoundedRectangle(cornerRadius: size * 0.3, style: .continuous)
        return ZStack {
            ForEach(1..<3) { ring in
                RoundedRectangle(cornerRadius: size * 0.3 + CGFloat(ring) * 14, style: .continuous)
                    .strokeBorder(Palette.Signal.accent.opacity(0.1 / Double(ring)), lineWidth: 1)
                    .frame(width: size + CGFloat(ring) * 28, height: size + CGFloat(ring) * 28)
            }
            tile
                .fill(
                    LinearGradient(
                        colors: [Palette.Signal.accent.opacity(0.16), Palette.Signal.accent.opacity(0.06)], startPoint: .top,
                        endPoint: .bottom)
                )
                .overlay(tile.strokeBorder(Palette.Signal.accent.opacity(0.18), lineWidth: 0.5))
                .frame(width: size, height: size)
            Image(systemName: "bell")
                .font(.system(size: size * 0.38, weight: .regular))
                .foregroundStyle(Palette.Signal.accentText)
            Image(systemName: "checkmark")
                .font(.system(size: Metrics.Inbox.illustrationBadge * 0.42, weight: .bold))
                .foregroundStyle(Palette.Ink.onAccent)
                .frame(width: Metrics.Inbox.illustrationBadge, height: Metrics.Inbox.illustrationBadge)
                .background(Circle().fill(Palette.Signal.accent))
                .background(Circle().fill(Palette.Surface.card).padding(-3))
                .offset(x: size / 2 - 4, y: size / 2 - 4)
        }
        .frame(width: size + 56, height: size + 56)
        .accessibilityHidden(true)
    }
}
