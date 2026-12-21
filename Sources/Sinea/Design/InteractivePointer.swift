import SwiftUI

struct InteractivePointer: ViewModifier {
    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        content.background {
            if isEnabled { PointingHandArea() }
        }
    }
}
