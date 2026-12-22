import SwiftUI

struct InteractivePointer: ViewModifier {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.isPointingHandSuppressed) private var isSuppressed

    func body(content: Content) -> some View {
        let shows = isEnabled && !isSuppressed
        content
            .overlay {
                if shows { PointingHandArea() }
            }
            .pointerStyle(shows ? .link : nil)
    }
}

extension EnvironmentValues {
    @Entry var isPointingHandSuppressed = false
}

extension View {
    func pointingHandSuppressed(_ suppressed: Bool) -> some View {
        environment(\.isPointingHandSuppressed, suppressed)
    }
}
