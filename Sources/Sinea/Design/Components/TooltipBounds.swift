import SwiftUI

struct TooltipBounds: ViewModifier {
    @State private var bounds = CGRect.infinite

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGRect.self) {
                $0.frame(in: .global)
            } action: {
                bounds = $0
            }
            .environment(\.tooltipBounds, bounds)
    }
}
