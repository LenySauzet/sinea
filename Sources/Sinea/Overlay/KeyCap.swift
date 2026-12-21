import SineaCore
import SwiftUI

struct KeyCap: View {
    enum Layer {
        case body
        case label
    }

    struct Appearance: Equatable {
        var shift: ShiftState
        var isUnderPointer: Bool
        var isPressed: Bool
        var isEmphasized: Bool
        var isDimmed: Bool
        var isPrimaryAction: Bool
    }

    let key: Key
    let layer: Layer
    let appearance: Appearance

    private var isInverted: Bool {
        appearance.isPrimaryAction || (key.role == .shift && appearance.shift != .off)
    }

    var body: some View {
        Group {
            switch layer {
            case .body: cap
            case .label: label
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .scaleEffect(appearance.isPressed ? 0.93 : 1)
        .animation(Motion.quick, value: appearance)
    }

    private var cap: some View {
        let shape = RoundedRectangle(cornerRadius: Metrics.keyRadius, style: .continuous)
        return
            shape
            .fill(fill)
            .strokeBorder(
                LinearGradient(
                    colors: [Color.white.opacity(isInverted ? 0 : 0.1), Palette.keyStroke.opacity(0.4)], startPoint: .top, endPoint: .bottom
                ),
                lineWidth: 0.75
            )
    }

    private var fill: Color {
        if isInverted { return Palette.ink.opacity(appearance.isPressed ? 0.75 : 0.94) }
        if appearance.isPressed { return Palette.keyPressed }
        if appearance.isUnderPointer { return Palette.keyHover }
        if appearance.isEmphasized { return Palette.keyEmphasis }
        return key.letter == nil ? Palette.functionKeyFill : Palette.keyFill
    }

    @ViewBuilder
    private var label: some View {
        switch key.role {
        case .letter(let character), .symbol(let character):
            Text(appearance.shift == .off ? String(character) : character.uppercased())
                .font(.system(size: 16, weight: appearance.isEmphasized ? .medium : .regular))
                .foregroundStyle(Palette.ink.opacity(appearance.isDimmed ? 0.45 : 0.9))
                .shadow(color: .white.opacity(appearance.isEmphasized ? 0.75 : 0), radius: 5)
                .shadow(color: Palette.trailEnd.opacity(appearance.isEmphasized ? 0.5 : 0), radius: 12)
        case .space:
            EmptyView()
        case .shift:
            symbol(appearance.shift == .locked ? "capslock.fill" : appearance.shift == .once ? "shift.fill" : "shift")
        case .backspace:
            symbol("delete.left")
        case .newline:
            symbol("return")
        }
    }

    private func symbol(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(isInverted ? Palette.inkInverse : Palette.secondaryText)
            .contentTransition(.symbolEffect(.replace))
    }
}
