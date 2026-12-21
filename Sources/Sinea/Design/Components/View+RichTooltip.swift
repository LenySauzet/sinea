import SwiftUI

extension View {
    func richTooltip(_ text: String, keys: [String] = [], alignment: Alignment = .top, isEnabled: Bool = true) -> some View {
        modifier(RichTooltip(text: text, keys: keys, alignment: alignment, isEnabled: isEnabled))
    }
}
