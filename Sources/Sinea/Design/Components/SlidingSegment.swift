import SwiftUI

struct SlidingSegment<Value: Hashable>: View {
    let label: String
    @Binding var selection: Value
    let options: [Value]
    let title: (Value) -> String
    var count: ((Value) -> Int)?
    @Namespace private var namespace
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 2) {
            ForEach(options, id: \.self) { option in
                segment(option)
            }
        }
        .padding(3)
        .background(Capsule(style: .continuous).fill(colorScheme == .dark ? .white.opacity(0.04) : .black.opacity(0.05)))
        .overlay(Capsule(style: .continuous).strokeBorder(Palette.Line.hairline, lineWidth: 0.5))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label)
    }

    private func segment(_ option: Value) -> some View {
        let isSelected = option == selection
        return Button {
            withAnimation(Motion.adaptive(Motion.segment, reduceMotion: reduceMotion)) { selection = option }
        } label: {
            HStack(spacing: 6) {
                Text(title(option))
                    .font(.system(size: 12.5, weight: isSelected ? .semibold : .medium))
                    .foregroundStyle(isSelected ? Palette.Ink.primary : Palette.Ink.secondary)
                if let count {
                    Text(count(option), format: .number.locale(DisplayFormat.numbers))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(isSelected ? Palette.Signal.accentText : Palette.Ink.tertiary)
                        .slidingNumber(Double(count(option)))
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 26)
            .background {
                if isSelected {
                    Capsule(style: .continuous)
                        .fill(colorScheme == .dark ? .white.opacity(0.1) : .white)
                        .shadow(color: .black.opacity(0.2), radius: 2, y: 1)
                        .matchedGeometryEffect(id: "selection", in: namespace)
                }
            }
            .contentShape(Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
        .interactivePointer()
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}
