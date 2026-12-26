import SwiftUI

struct EntryField: ViewModifier {
    let isFocused: Bool

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
        content
            .textFieldStyle(.plain)
            .foregroundStyle(Palette.Ink.primary)
            .padding(.horizontal, Space.s + 2)
            .padding(.vertical, 7)
            .background(shape.fill(Palette.Surface.card))
            .overlay(shape.strokeBorder(isFocused ? Palette.Signal.accent : Palette.Line.control, lineWidth: 1))
            .animation(Motion.focus, value: isFocused)
    }
}
