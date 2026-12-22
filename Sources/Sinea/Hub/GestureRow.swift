import SwiftUI

struct GestureRow: View {
    let gesture: HubGesture
    let isSelected: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            HStack(spacing: 10) {
                Image(systemName: gesture.symbol)
                    .font(.system(size: Metrics.Hub.sidebarSymbol - 2, weight: .regular))
                    .foregroundStyle(isSelected ? AnyShapeStyle(Palette.Signal.accentText) : AnyShapeStyle(.primary))
                    .frame(width: Metrics.Hub.sidebarSymbolWidth)
                Text(gesture.title)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
                    .foregroundStyle(gesture.isTurnedOff ? AnyShapeStyle(Palette.Ink.tertiary) : AnyShapeStyle(.primary))
                    .lineLimit(1)
                Spacer(minLength: Space.xs)
                if gesture.isTurnedOff {
                    Text("Off").textRole(.caption).foregroundStyle(Palette.Ink.tertiary)
                }
            }
        }
        .buttonStyle(SidebarRowStyle(isSelected: isSelected))
        .sidebarSelectionSource(isSelected)
        .accessibilityLabel(gesture.spokenDescription)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
