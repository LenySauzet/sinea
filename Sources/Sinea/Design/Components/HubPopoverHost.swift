import SwiftUI

struct HubPopoverHost: ViewModifier {
    @State private var isPresenting = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .transformEnvironment(\.isPointingHandSuppressed) { if isPresenting { $0 = true } }
            .onPreferenceChange(HubPopoverPresenceKey.self) { isPresenting = $0 }
            .overlayPreferenceValue(HubPopoverKey.self) { request in
                GeometryReader { proxy in
                    ZStack(alignment: .topLeading) {
                        if let request {
                            let anchor = proxy[request.anchor]
                            Color.clear
                                .contentShape(Rectangle())
                                .gesture(DragGesture(minimumDistance: 0).onChanged { _ in request.dismiss() })
                                .accessibilityHidden(true)
                            HubPopoverLayout(anchor: anchor, alignment: request.alignment) {
                                HubPopover(label: request.label, dismiss: request.dismiss) { request.content }
                            }
                            .id(request.label)
                            .transition(transition(from: origin(of: anchor, in: proxy.size)))
                        }
                    }
                    .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
                }
                .onReceive(NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification)) { _ in request?.dismiss() }
            }
    }

    private func origin(of anchor: CGRect, in size: CGSize) -> UnitPoint {
        guard size.width > 0, size.height > 0 else { return .top }
        return UnitPoint(x: anchor.midX / size.width, y: anchor.maxY / size.height)
    }

    private func transition(from origin: UnitPoint) -> AnyTransition {
        if reduceMotion { return .opacity.animation(Motion.reduced) }
        return .asymmetric(
            insertion: .scale(scale: Motion.popoverRestingScale, anchor: origin).combined(with: .opacity).animation(Motion.popoverIn),
            removal: .scale(scale: 0.97, anchor: origin).combined(with: .opacity).animation(Motion.popoverOut))
    }
}
