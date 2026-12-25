import SwiftUI

struct InboxRow: View {
    let item: InboxItem
    let now: Date
    let perform: () -> Void
    @State private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: perform) {
            HStack(alignment: .top, spacing: Space.m) {
                tile
                VStack(alignment: .leading, spacing: Space.xxs + 1) {
                    HStack(alignment: .firstTextBaseline, spacing: Space.s) {
                        Text(item.title)
                            .textRole(.control)
                            .foregroundStyle(Palette.Ink.primary)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: Space.s)
                        Text(DisplayFormat.relative(item.date, now: now))
                            .textRole(.caption)
                            .foregroundStyle(Palette.Ink.tertiary)
                            .fixedSize()
                        unreadDot
                    }
                    Text(item.message)
                        .textRole(.callout)
                        .foregroundStyle(Palette.Ink.secondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    link
                        .padding(.top, Space.xs)
                }
            }
            .padding(Metrics.Inbox.rowInset)
            .background(
                RoundedRectangle(cornerRadius: Radius.row, style: .continuous)
                    .fill(isHovered ? Palette.Navigation.panelHover : .clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .interactivePointer()
        .hoverState($isHovered)
        .animation(isHovered ? Motion.hoverIn : Motion.hoverOut, value: isHovered)
        .accessibilityElement(children: .combine)
        .accessibilityValue(item.isRead ? "" : "Unread")
    }

    private var tile: some View {
        Image(systemName: item.symbol)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(item.tint)
            .frame(width: Metrics.Inbox.tile, height: Metrics.Inbox.tile)
            .background(
                RoundedRectangle(cornerRadius: Metrics.Inbox.tileRadius, style: .continuous)
                    .fill(item.tint.opacity(0.12))
            )
            .accessibilityHidden(true)
    }

    private var unreadDot: some View {
        Circle()
            .fill(Palette.Signal.accent)
            .frame(width: Metrics.Inbox.unreadDot, height: Metrics.Inbox.unreadDot)
            .scaleEffect(item.isRead ? 0.4 : 1)
            .opacity(item.isRead ? 0 : 1)
            .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 3.5 }
            .accessibilityHidden(true)
    }

    private var link: some View {
        HStack(spacing: Space.xs) {
            Text(item.actionTitle)
            Image(systemName: "arrow.right")
                .font(.system(size: 9.5, weight: .bold))
                .offset(x: isHovered && !reduceMotion ? 2 : 0)
        }
        .font(.system(size: 12, weight: .medium))
        .foregroundStyle(Palette.Signal.accentText)
    }
}
