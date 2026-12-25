import SwiftUI

struct HubPopover<Content: View>: View {
    let label: String
    let dismiss: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.panel, style: .continuous)
        content
            .background(shape.fill(Palette.Surface.card))
            .clipShape(shape)
            .overlay(shape.strokeBorder(Palette.Line.separator, lineWidth: 0.5))
            .compositingGroup()
            .elevation(.popover)
            .onKeyPress(.escape) {
                dismiss()
                return .handled
            }
            .onExitCommand(perform: dismiss)
            .accessibilityElement(children: .contain)
            .accessibilityLabel(label)
            .accessibilityAddTraits(.isModal)
    }
}
