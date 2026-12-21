import SwiftUI

struct CapsuleButtonStyle: ButtonStyle {
    enum Kind {
        case primary
        case secondary
        case quiet
    }

    let kind: Kind
    var minWidth: CGFloat = 0
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: kind == .primary ? .medium : .regular))
            .foregroundStyle(foreground)
            .padding(.horizontal, kind == .quiet ? Space.xs : Space.l)
            .frame(minWidth: minWidth, minHeight: 30)
            .background(Capsule(style: .continuous).fill(fill(pressed: configuration.isPressed)))
            .contentShape(Capsule(style: .continuous))
            .scaleEffect(configuration.isPressed && kind != .quiet && !reduceMotion ? 0.97 : 1)
            .animation(Motion.adaptive(Motion.press, reduceMotion: reduceMotion), value: configuration.isPressed)
    }

    private var foreground: Color {
        guard isEnabled else { return Palette.Ink.disabled }
        switch kind {
        case .primary: return Palette.Ink.onAccent
        case .secondary: return Palette.Ink.primary
        case .quiet: return Palette.Ink.secondary
        }
    }

    private func fill(pressed: Bool) -> Color {
        switch kind {
        case .primary where !isEnabled: Palette.Surface.raised
        case .primary: pressed ? Palette.Signal.accentPressed : Palette.Signal.accent
        case .secondary: colorScheme == .dark ? .white.opacity(pressed ? 0.16 : 0.1) : .black.opacity(pressed ? 0.1 : 0.06)
        case .quiet: .clear
        }
    }
}

extension ButtonStyle where Self == CapsuleButtonStyle {
    static var primaryCapsule: CapsuleButtonStyle { CapsuleButtonStyle(kind: .primary) }
    static var secondaryCapsule: CapsuleButtonStyle { CapsuleButtonStyle(kind: .secondary) }
    static var quiet: CapsuleButtonStyle { CapsuleButtonStyle(kind: .quiet) }
}
