import SwiftUI

struct HubPopoverSource<Panel: View>: ViewModifier {
    @Binding var isPresented: Bool
    let label: String
    let alignment: HorizontalAlignment
    @ViewBuilder let panel: () -> Panel

    func body(content: Content) -> some View {
        let shown = isPresented ? AnyView(panel()) : nil
        let dismiss = { isPresented = false }
        content
            .transformEnvironment(\.pinnedInteraction) { if isPresented { $0 = .hovered } }
            .anchorPreference(key: HubPopoverKey.self, value: .bounds) { anchor in
                shown.map { HubPopoverRequest(label: label, alignment: alignment, anchor: anchor, content: $0, dismiss: dismiss) }
            }
            .preference(key: HubPopoverPresenceKey.self, value: isPresented)
    }
}
