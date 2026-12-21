import SwiftUI

struct ToastCapsule: View {
    let toast: Toast
    var perform: () -> Void = {}

    var body: some View {
        let shape = Capsule(style: .continuous)
        HStack(spacing: 8) {
            Image(systemName: toast.symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Palette.Tooltip.success)
                .accessibilityHidden(true)
            Text(toast.message)
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(Palette.Tooltip.ink)
                .lineLimit(1)
            if let action = toast.action {
                Rectangle().fill(Palette.Tooltip.separator).frame(width: 0.5, height: 14)
                Button(action.title, action: perform)
                    .buttonStyle(.plain)
                    .interactivePointer()
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(Palette.Tooltip.actionInk)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 34)
        .background(shape.fill(Palette.Tooltip.toastFill))
        .overlay(shape.strokeBorder(Palette.Tooltip.border, lineWidth: 0.5))
        .elevation(.toast)
        .environment(\.colorScheme, .dark)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.updatesFrequently)
    }
}
