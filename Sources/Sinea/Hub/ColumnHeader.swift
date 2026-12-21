import SwiftUI

struct ColumnHeader: View {
    let title: String
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(title)
                if isActive {
                    Image(systemName: "chevron.down").font(.system(size: 8, weight: .bold))
                }
            }
            .font(.system(size: 11.5, weight: .medium))
            .foregroundStyle(isActive ? Palette.Ink.secondary : Palette.Ink.tertiary)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .interactivePointer()
        .accessibilityAddTraits(isActive ? .isSelected : [])
        .accessibilityHint("Sorts the list")
    }
}
