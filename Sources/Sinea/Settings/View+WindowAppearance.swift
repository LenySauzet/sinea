import SwiftUI

extension View {
    func windowAppearance(_ appearance: Appearance) -> some View {
        background(WindowAppearance(appearance: appearance).accessibilityHidden(true))
    }
}
