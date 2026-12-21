import SwiftUI

struct SidebarSelection: View {
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.row, style: .continuous)
        shape
            .fill(Palette.Navigation.selection)
            .overlay(shape.strokeBorder(Palette.Navigation.selectionEdge, lineWidth: 0.5))
            .shadow(color: Palette.Navigation.selectionShadow, radius: 1.5, y: 1)
            .accessibilityHidden(true)
    }
}
