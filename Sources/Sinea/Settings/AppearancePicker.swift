import SwiftUI

struct AppearancePicker: View {
    @Binding var selection: Appearance

    var body: some View {
        HStack(spacing: 18) {
            ForEach(Appearance.allCases) { appearance in
                let isSelected = appearance == selection
                Button {
                    selection = appearance
                } label: {
                    VStack(spacing: 7) {
                        AppearanceThumbnail(appearance: appearance, isSelected: isSelected)
                        Text(appearance.title)
                            .font(.system(size: 11.5, weight: isSelected ? .semibold : .regular))
                            .foregroundStyle(isSelected ? Palette.Ink.primary : Palette.Ink.secondary)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .interactivePointer()
                .accessibilityLabel(appearance.title)
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Appearance")
    }
}
