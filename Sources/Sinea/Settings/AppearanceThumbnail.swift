import SwiftUI

struct AppearanceThumbnail: View {
    static let size = CGSize(width: 112, height: 70)

    let appearance: Appearance
    let isSelected: Bool
    @Environment(\.isFocused) private var isFocused

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.row, style: .continuous)
        HStack(spacing: 0) {
            switch appearance {
            case .dark: window(.dark)
            case .light: window(.light)
            case .system:
                window(.dark)
                window(.light)
            }
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .clipShape(shape)
        .overlay(shape.strokeBorder(isSelected ? Palette.Signal.accent : Palette.Line.separator, lineWidth: isSelected ? 2 : 0.5))
        .focusRing(isSelected || isFocused, in: shape)
        .animation(Motion.chip, value: isSelected)
    }

    private func window(_ scheme: ColorScheme) -> some View {
        HStack(spacing: 4) {
            VStack(alignment: .leading, spacing: 4) {
                Circle().fill(Palette.Signal.accent).frame(width: 7, height: 7)
                ForEach(0..<3) { index in
                    Capsule()
                        .fill(index == 0 ? Palette.Signal.accentText.opacity(0.6) : Palette.Ink.tertiary.opacity(0.5))
                        .frame(width: 18, height: 3)
                }
            }
            .padding(5)
            .frame(maxHeight: .infinity, alignment: .top)
            VStack(alignment: .leading, spacing: 4) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(LinearGradient(colors: [Color(hex: 0x2A1E70), Color(hex: 0x7A5AD8)], startPoint: .leading, endPoint: .trailing))
                    .frame(height: 18)
                HStack(spacing: 3) {
                    ForEach(0..<3) { _ in RoundedRectangle(cornerRadius: 2).fill(Palette.Surface.card).frame(height: 14) }
                }
            }
            .padding(5)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(RoundedRectangle(cornerRadius: 5).fill(Palette.Surface.panel))
            .padding(.vertical, 4)
            .padding(.trailing, 4)
        }
        .background(Palette.Surface.base)
        .environment(\.colorScheme, scheme)
    }
}
