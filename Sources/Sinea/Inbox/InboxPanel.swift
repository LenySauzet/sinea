import SwiftUI

struct InboxPanel: View {
    let items: [InboxItem]
    var now = Date.now
    let markAllRead: () -> Void
    let perform: (InboxItem) -> Void
    @State private var isMarkHovered = false
    @FocusState private var isFocused: Bool
    @AccessibilityFocusState private var isTitleFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            if items.isEmpty {
                InboxCaughtUp()
                    .frame(maxWidth: .infinity)
                    .frame(height: Metrics.Inbox.emptyHeight)
            } else {
                list
            }
        }
        .frame(width: Metrics.Inbox.width)
        .animation(Motion.adaptive(Motion.state, reduceMotion: reduceMotion), value: items)
        .onAppear {
            isFocused = true
            isTitleFocused = true
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Notifications")
                .font(.system(size: 17, weight: .semibold))
                .tracking(-0.2)
                .foregroundStyle(Palette.Ink.primary)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($isTitleFocused)
                .focusable()
                .focused($isFocused)
                .focusEffectDisabled()
            Spacer(minLength: Space.s)
            if items.contains(where: { !$0.isRead }) {
                Button("Mark All as Read", action: markAllRead)
                    .buttonStyle(.plain)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(isMarkHovered ? Palette.Ink.primary : Palette.Ink.secondary)
                    .interactivePointer()
                    .hoverState($isMarkHovered)
                    .animation(isMarkHovered ? Motion.hoverIn : Motion.hoverOut, value: isMarkHovered)
                    .transition(.opacity)
            }
        }
        .padding(.horizontal, Space.l + Space.xs)
        .padding(.top, Space.l + Space.xs)
        .padding(.bottom, Space.m)
    }

    private var list: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    if index > 0 {
                        Rectangle()
                            .fill(Palette.Line.hairline)
                            .frame(height: 0.5)
                            .padding(.horizontal, Metrics.Inbox.rowInset)
                    }
                    InboxRow(item: item, now: now) { perform(item) }
                }
            }
            .padding(.horizontal, Metrics.Inbox.listInset)
            .padding(.bottom, Metrics.Inbox.listInset)
            .rigidScrollEdges()
        }
        .scrollEdgeFade()
        .frame(maxHeight: Metrics.Inbox.listHeight)
        .fixedSize(horizontal: false, vertical: true)
    }
}
