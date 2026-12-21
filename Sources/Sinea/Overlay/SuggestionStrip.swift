import SwiftUI

struct SuggestionStrip: View {
    private static let slotOrder = [1, 0, 2]

    let typing: TypingState
    let onSelect: (Int) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(Self.slotOrder.enumerated()), id: \.element) { position, index in
                if position > 0 {
                    Rectangle()
                        .frame(width: 1, height: 12)
                        .animation(Motion.quick) { $0.foregroundStyle(Color.white.opacity(hasSuggestions && !isCompleting ? 0.08 : 0)) }
                }
                slot(index)
            }
        }
        .padding(.horizontal, 4)
    }

    private var hasSuggestions: Bool {
        !typing.suggestions.isEmpty
    }

    private var isCompleting: Bool {
        typing.suggestionKind == .predictions && typing.completion != nil
    }

    private func slot(_ index: Int) -> some View {
        let word = typing.suggestions.indices.contains(index) ? typing.suggestions[index] : nil
        let isSelected = index == typing.selectedSuggestion
        let isPrediction = typing.suggestionKind == .predictions
        let isFeatured = isCompleting && index == 0
        let label = isCompleting && index == 1 ? word.map { "«\($0)»" } : word
        return Button {
            onSelect(index)
        } label: {
            MorphingText(text: label ?? "")
                .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                .lineLimit(1)
                .animation(Motion.quick) { text in
                    text
                        .foregroundStyle(
                            isSelected || isFeatured || (isPrediction && index == 0 && !isCompleting)
                                ? Palette.primaryText : Palette.secondaryText
                        )
                        .blur(radius: word == nil ? 4 : 0)
                        .opacity(word == nil ? 0 : 1)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background {
                    Capsule()
                        .fill(Palette.keyFill)
                        .padding(.vertical, 3)
                        .padding(.horizontal, 6)
                        .opacity(isFeatured ? 1 : 0)
                        .animation(Motion.quick, value: isFeatured)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(word == nil)
    }
}
