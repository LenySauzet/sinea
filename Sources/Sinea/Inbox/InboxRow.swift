import SwiftUI

struct InboxRow: View {
    let item: InboxItem
    let now: Date
    let perform: () -> Void
    @State private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(alignment: .top, spacing: Space.m) {
            Image(systemName: item.symbol)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(item.needsAttention ? Palette.Signal.warning : Palette.Signal.accentText)
                .frame(width: Metrics.Inbox.icon, height: Metrics.Inbox.icon)
                .background(Circle().fill(item.needsAttention ? Palette.Signal.warning.opacity(0.14) : Palette.Signal.accentWash))
                .overlay(alignment: .topTrailing) {
                    if !item.isRead {
                        Circle()
                            .fill(Palette.Signal.accent)
                            .frame(width: Metrics.Inbox.unreadDot, height: Metrics.Inbox.unreadDot)
                            .overlay(Circle().strokeBorder(Palette.Surface.panel, lineWidth: 1.5).padding(-1.5))
                            .transition(.scale.combined(with: .opacity))
                            .accessibilityLabel("Unread")
                    }
                }
            VStack(alignment: .leading, spacing: Space.xs) {
                HStack(alignment: .firstTextBaseline, spacing: Space.s) {
                    AccentedText(item.title, role: .notice, accent: Palette.Signal.accentText)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Text(DisplayFormat.relative(item.date, now: now))
                        .textRole(.caption)
                        .foregroundStyle(Palette.Ink.tertiary)
                        .fixedSize()
                }
                Text(item.message)
                    .textRole(.callout)
                    .foregroundStyle(Palette.Ink.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button(action: perform) {
                    HStack(spacing: Space.xs) {
                        Text(item.actionTitle)
                        Image(systemName: "arrow.right")
                            .font(.system(size: 10, weight: .bold))
                            .offset(x: isHovered && !reduceMotion ? 2 : 0)
                    }
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(Palette.Signal.accentText)
                    .opacity(isHovered ? 0.8 : 1)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .interactivePointer()
                .hoverState($isHovered)
                .animation(isHovered ? Motion.hoverIn : Motion.hoverOut, value: isHovered)
                .padding(.top, Space.xxs)
            }
        }
        .padding(.vertical, Space.m)
        .accessibilityElement(children: .combine)
    }
}
