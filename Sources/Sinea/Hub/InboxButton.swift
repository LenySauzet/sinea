import SwiftUI

struct InboxButton: View {
    let inbox: InboxCenter
    let perform: (InboxItem) -> Void
    @State private var isPresented = false
    @State private var rings = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let unread = inbox.unreadCount
        Button {
            isPresented.toggle()
        } label: {
            Image(systemName: "bell")
                .font(.system(size: Metrics.Hub.titlebarActionGlyph))
                .symbolEffect(.wiggle, value: rings)
                .overlay(alignment: .topTrailing) {
                    if unread > 0 {
                        Circle()
                            .fill(Palette.Signal.accent)
                            .frame(width: Metrics.Titlebar.badge, height: Metrics.Titlebar.badge)
                            .overlay(Circle().strokeBorder(Palette.Surface.base, lineWidth: 1.5).padding(-1.5))
                            .offset(x: 1, y: -1)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .animation(Motion.adaptive(Motion.grant, reduceMotion: reduceMotion), value: unread > 0)
        }
        .buttonStyle(.titlebar)
        .richTooltip(unread > 0 ? "Notifications · \(unread) unread" : "Notifications", alignment: .bottom, isEnabled: !isPresented)
        .accessibilityLabel("Notifications")
        .accessibilityValue(unread > 0 ? "\(unread) unread" : "")
        .popover(isPresented: $isPresented, arrowEdge: .bottom) {
            InboxPanel(items: inbox.items, markAllRead: inbox.markAllRead) { item in
                isPresented = false
                perform(item)
            }
        }
        .onChange(of: unread) { old, new in
            if new > old, !reduceMotion { rings += 1 }
        }
    }
}
