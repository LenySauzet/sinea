import SineaCore
import SwiftUI

struct MiniWidget: View {
    static let scale: CGFloat = 0.4
    private static let layout = KeyboardLayout.make(.qwerty)
    private static let keyboard = Metrics.keyboardSize(layout)
    static let panel = CGSize(
        width: (keyboard.width + Metrics.panelPadding * 2) * scale,
        height: (keyboard.height + Metrics.draftMinimumHeight + Metrics.panelPadding * 2) * scale)

    let openness: Double

    var body: some View {
        let open = CGFloat(max(openness, 0))
        let settled = min(open, 1)
        let pill = Metrics.pillRestingSize
        let width = pill.width + (Self.panel.width - pill.width) * open
        let height = pill.height + (Self.panel.height - pill.height) * open
        let radius = pill.height / 2 + (Metrics.panelRadius * Self.scale - pill.height / 2) * settled
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        let reveal = Easing.segment(openness, 0.3, 1)
        ZStack(alignment: .bottom) {
            shape.fill(LinearGradient(colors: [Color(hex: 0x1B1B23), Color(hex: 0x111116)], startPoint: .top, endPoint: .bottom))
            composer
                .frame(width: Self.panel.width, height: Self.panel.height)
                .scaleEffect(0.97 + 0.03 * reveal, anchor: .bottom)
                .blur(radius: 20 * Self.scale * (1 - reveal))
                .opacity(reveal)
        }
        .frame(width: width, height: height)
        .clipShape(shape)
        .overlay(shape.strokeBorder(.white.opacity(0.22 - 0.12 * settled), lineWidth: 0.75))
        .overlay(
            shape.inset(by: 0.75).stroke(
                LinearGradient(colors: [.white.opacity(0.1 * settled), .clear], startPoint: .top, endPoint: .center), lineWidth: 0.75)
        )
        .shadow(color: .black.opacity(0.6), radius: 16, y: 10)
        .background {
            EllipticalGradient(colors: [GestureCanvas.accent.opacity(0.55), GestureCanvas.accent.opacity(0)])
                .frame(width: width * 1.25, height: height * 0.9)
                .offset(y: height * 0.32)
                .opacity(reveal)
        }
        .frame(width: Self.panel.width, height: Self.panel.height, alignment: .bottom)
    }

    private var composer: some View {
        let pitch = Metrics.keyPitch * Self.scale
        return VStack(alignment: .leading, spacing: 0) {
            RoundedRectangle(cornerRadius: 0.5)
                .fill(Palette.caret)
                .frame(width: 1, height: Metrics.draftLineHeight * Self.scale)
                .shadow(color: Palette.caret.opacity(0.9), radius: 3)
                .padding(.horizontal, Metrics.panelPadding * Self.scale + 2)
                .frame(height: Metrics.draftMinimumHeight * Self.scale)
            ZStack(alignment: .topLeading) {
                ForEach(Self.layout.keys) { key in
                    cap(key)
                        .frame(width: CGFloat(key.width) * pitch - Metrics.keyGap * Self.scale, height: pitch - Metrics.keyGap * Self.scale)
                        .position(x: CGFloat(key.center.x) * pitch, y: CGFloat(key.center.y) * pitch)
                }
            }
            .frame(width: Self.keyboard.width * Self.scale, height: Self.keyboard.height * Self.scale)
        }
        .padding(Metrics.panelPadding * Self.scale)
    }

    private func cap(_ key: Key) -> some View {
        let shape = RoundedRectangle(cornerRadius: Metrics.keyRadius * Self.scale, style: .continuous)
        return
            shape
            .fill(key.letter == nil ? Palette.functionKeyFill : Palette.keyFill)
            .strokeBorder(
                LinearGradient(colors: [.white.opacity(0.1), Palette.keyStroke.opacity(0.4)], startPoint: .top, endPoint: .bottom),
                lineWidth: 0.5
            )
            .overlay { label(key.role) }
    }

    @ViewBuilder
    private func label(_ role: Key.Role) -> some View {
        switch role {
        case .letter(let character), .symbol(let character):
            Text(String(character))
                .font(.system(size: 16 * Self.scale, weight: .medium))
                .foregroundStyle(Palette.ink.opacity(0.88))
        case .space:
            EmptyView()
        case .shift:
            symbol("shift")
        case .backspace:
            symbol("delete.left")
        case .newline:
            symbol("return")
        }
    }

    private func symbol(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 13 * Self.scale, weight: .medium))
            .foregroundStyle(Palette.secondaryText)
    }
}
