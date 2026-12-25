import SwiftUI

struct SearchField: View {
    let prompt: String
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    var width: CGFloat = 230

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.row, style: .continuous)
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 12))
                .foregroundStyle(Palette.Ink.tertiary)
                .accessibilityHidden(true)
            TextField("Search", text: $text, prompt: Text(prompt).foregroundStyle(Palette.Ink.tertiary))
                .textFieldStyle(.plain)
                .font(.system(size: 12.5))
                .foregroundStyle(Palette.Ink.primary)
                .focused(isFocused)
                .onExitCommand { text = "" }
            if text.isEmpty {
                KeyChip("⌘F").accessibilityHidden(true)
            } else {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill").font(.system(size: 12)).foregroundStyle(Palette.Ink.tertiary)
                }
                .buttonStyle(.plain)
                .interactivePointer()
                .accessibilityLabel("Clear Search")
            }
        }
        .padding(.leading, 10)
        .padding(.trailing, 4)
        .frame(width: width, height: 30)
        .background(shape.fill(Palette.Surface.card))
        .overlay(shape.strokeBorder(Palette.Line.separator, lineWidth: 0.5))
        .focusRing(isFocused.wrappedValue, in: shape)
    }
}
