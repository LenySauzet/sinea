import SwiftUI

extension View {
    func hoverFill(_ kind: HoverFill<RoundedRectangle>.Kind, cornerRadius: CGFloat? = nil, isSelected: Bool = false) -> some View {
        let radius = cornerRadius ?? (kind == .row ? Radius.row : Radius.card)
        return modifier(HoverFill(kind: kind, shape: RoundedRectangle(cornerRadius: radius, style: .continuous), isSelected: isSelected))
    }
}
