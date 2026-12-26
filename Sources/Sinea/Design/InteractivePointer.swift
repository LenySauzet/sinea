import SwiftUI

struct InteractivePointer: ViewModifier {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.isPointingHandSuppressed) private var isSuppressed
    @Environment(\.pointingHands) private var hands
    @Environment(\.pointerClip) private var clip
    @State private var id = UUID()

    func body(content: Content) -> some View {
        let shows = isEnabled && !isSuppressed
        content
            .onGeometryChange(for: CGRect?.self) { proxy in
                shows ? proxy.frame(in: .global).intersection(clip) : nil
            } action: { frame in
                hands?.place(id, at: frame)
            }
            .onDisappear { hands?.place(id, at: nil) }
    }
}

extension EnvironmentValues {
    @Entry var isPointingHandSuppressed = false
    @Entry var pointingHands: PointingHands?
    @Entry var pointerClip = CGRect.infinite
    @Entry var isScrolling = false
    @Entry var tooltipBounds = CGRect.infinite
}

extension View {
    func pointingHandSuppressed(_ suppressed: Bool) -> some View {
        environment(\.isPointingHandSuppressed, suppressed)
    }
}
