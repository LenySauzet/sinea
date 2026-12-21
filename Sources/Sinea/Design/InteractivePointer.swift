import SwiftUI

struct InteractivePointer: ViewModifier {
    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        content
            .pointerStyle(isEnabled ? .link : nil)
            .background {
                if isEnabled { PointingHandArea() }
            }
    }
}
