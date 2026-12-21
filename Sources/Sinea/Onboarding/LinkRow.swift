import SwiftUI

struct LinkRow: View {
    let symbol: String
    let title: String
    let detail: String
    let action: () -> Void
    @State private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            HStack(spacing: Space.m) {
                Image(systemName: symbol)
                    .font(.system(size: 15))
                    .foregroundStyle(Palette.Signal.accentText)
                    .frame(width: 22)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text(title).textRole(.headline).foregroundStyle(Palette.Ink.primary)
                    Text(detail).textRole(.caption).foregroundStyle(Palette.Ink.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Palette.Ink.tertiary)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Space.l)
            .frame(height: 52)
            .background(isHovered ? Color.white.opacity(0.04) : .clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .interactivePointer()
        .onHover { hovering in
            withAnimation(Motion.adaptive(hovering ? Motion.hoverIn : Motion.hoverOut, reduceMotion: reduceMotion)) { isHovered = hovering }
        }
    }
}
