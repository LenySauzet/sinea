import SwiftUI

struct InboxPanel: View {
    let items: [InboxItem]
    var now = Date.now
    let markAllRead: () -> Void
    let perform: (InboxItem) -> Void
    @FocusState private var isFocused: Bool
    @AccessibilityFocusState private var isTitleFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                AccentedText("*Notifications*", role: .popover, accent: Palette.Ink.primary)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($isTitleFocused)
                    .focusable()
                    .focused($isFocused)
                    .focusEffectDisabled()
                Spacer(minLength: Space.s)
                if items.contains(where: { !$0.isRead }) {
                    Button("Mark All as Read", action: markAllRead)
                        .buttonStyle(.pill(.quiet, size: .small))
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, Space.l)
            .padding(.top, Space.l)
            .padding(.bottom, Space.s)
            if items.isEmpty {
                empty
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

    private var list: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    if index > 0 {
                        Rectangle().fill(Palette.Line.hairline).frame(height: 0.5).padding(.leading, Metrics.Inbox.icon + Space.m)
                    }
                    InboxRow(item: item, now: now) { perform(item) }
                }
            }
            .padding(.horizontal, Space.l)
            .padding(.bottom, Space.s)
            .rigidScrollEdges()
        }
        .scrollEdgeFade()
        .frame(maxHeight: Metrics.Inbox.listHeight)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var empty: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
        return VStack(spacing: Space.s) {
            ZStack {
                ExposurePlate(mood: .ink, ribbons: 18)
                    .opacity(0.9)
                AccentedText("You’re all *caught up*", role: .card, color: Palette.Ink.onWell)
            }
            .frame(height: Metrics.Inbox.plateHeight)
            .clipShape(shape)
            .overlay(shape.strokeBorder(Palette.Line.hairline, lineWidth: 0.5))
            Text("Updates, milestones and anything that needs you will show up here.")
                .font(.system(size: 12.5).italic())
                .foregroundStyle(Palette.Ink.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Space.l)
        }
        .padding([.horizontal, .bottom], Space.l)
        .padding(.top, Space.xs)
    }
}
