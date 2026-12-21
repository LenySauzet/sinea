import SwiftUI

extension View {
    func focusRing(_ isVisible: Bool, in shape: some InsettableShape) -> some View {
        modifier(FocusRing(isVisible: isVisible, shape: shape))
    }
}
