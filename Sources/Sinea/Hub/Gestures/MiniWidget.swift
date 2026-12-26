import SineaCore
import SwiftUI

struct MiniWidget: View {
    nonisolated static let scale: CGFloat = 0.6
    nonisolated static let keyboard = Metrics.keyboardSize(KeyboardLayout.make(.qwerty))
    nonisolated static let panel = CGSize(
        width: (keyboard.width + Metrics.panelPadding * 2) * scale,
        height: (keyboard.height + Metrics.draftMinimumHeight + Metrics.suggestionHeight + Metrics.panelPadding * 2) * scale)
    private static let qwerty = KeyboardLayout.make(.qwerty)
    private static let azerty = KeyboardLayout.make(.azerty)
    private static let draftInset: CGFloat = 8
    private static let suggestionOrder = [1, 0, 2]

    let demo: GestureDemo
    let frame: GestureFrame
    var draftOpacity = 1.0

    var body: some View {
        let openness = demo.opensKeyboard ? frame.unfold : 1
        let open = CGFloat(max(openness, 0))
        let settled = min(open, 1)
        let hover = CGFloat(frame.pillHover) * (1 - settled)
        let pill = Metrics.pillRestingSize
        let width = pill.width + (Self.panel.width - pill.width) * open
        let height = pill.height + (Self.panel.height - pill.height) * open
        let radius = pill.height / 2 + (Metrics.panelRadius * Self.scale - pill.height / 2) * settled
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        let reveal = Easing.segment(openness, 0.3, 1)
        ZStack(alignment: .bottom) {
            shape.fill(LinearGradient(colors: [Color(hex: 0x18181F), Color(hex: 0x101015)], startPoint: .top, endPoint: .bottom))
            shape.fill(.white.opacity(0.2 * hover))
            content
                .frame(width: Self.panel.width, height: Self.panel.height)
                .scaleEffect(0.96 + 0.04 * reveal, anchor: .bottom)
                .blur(radius: 12 * Self.scale * (1 - reveal))
                .opacity(reveal)
        }
        .frame(width: width, height: height, alignment: .bottom)
        .clipShape(shape)
        .overlay(shape.strokeBorder(.white.opacity(0.22 - 0.1 * settled + 0.3 * hover), lineWidth: 0.75))
        .overlay(
            shape.inset(by: 0.75).stroke(
                LinearGradient(colors: [.white.opacity(0.08 * settled), .clear], startPoint: .top, endPoint: .center), lineWidth: 0.75)
        )
        .scaleEffect(1 + 0.2 * hover, anchor: .bottom)
        .shadow(color: .black.opacity(0.55), radius: 18, y: 12)
        .frame(width: Self.panel.width, height: Self.panel.height, alignment: .bottom)
    }

    private var content: some View {
        VStack(spacing: 0) {
            DraftLine(demo: demo, frame: frame)
                .opacity(draftOpacity)
                .padding(.horizontal, (Metrics.panelPadding + Self.draftInset) * Self.scale)
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: Metrics.draftMinimumHeight * Self.scale)
                .clipped()
            suggestions
                .opacity(draftOpacity)
                .frame(height: Metrics.suggestionHeight * Self.scale)
            keys
        }
        .padding(Metrics.panelPadding * Self.scale)
    }

    private var layout: KeyboardLayout {
        demo.layoutID == .azerty ? Self.azerty : Self.qwerty
    }

    private var keys: some View {
        let pitch = Metrics.keyPitch * Self.scale
        return ZStack(alignment: .topLeading) {
            ForEach(layout.keys) { key in
                cap(key, lit: key.letter.flatMap { frame.keyGlow[$0] } ?? 0)
                    .frame(width: CGFloat(key.width) * pitch - Metrics.keyGap * Self.scale, height: pitch - Metrics.keyGap * Self.scale)
                    .position(x: CGFloat(key.center.x) * pitch, y: CGFloat(key.center.y) * pitch)
            }
        }
        .frame(width: Self.keyboard.width * Self.scale, height: Self.keyboard.height * Self.scale)
    }

    private func cap(_ key: Key, lit: Double) -> some View {
        let shape = RoundedRectangle(cornerRadius: Metrics.keyRadius * Self.scale, style: .continuous)
        let press: CGFloat = key.letter != nil && key.letter == frame.pressedKey ? CGFloat(frame.keyPress) : 0
        let stroke = LinearGradient(colors: [.white.opacity(0.1), Palette.keyStroke.opacity(0.4)], startPoint: .top, endPoint: .bottom)
        return ZStack {
            shape.fill(key.letter == nil ? Palette.functionKeyFill : Palette.keyFill)
            shape.fill(Palette.keyEmphasis.opacity(lit))
            shape.fill(GestureCanvas.accent.opacity(0.32 * lit))
            shape.strokeBorder(stroke, lineWidth: 0.5)
            label(key.role, lit: lit)
                .opacity(1 - frame.cursorMode)
        }
        .scaleEffect(1 - 0.07 * press)
    }

    @ViewBuilder
    private func label(_ role: Key.Role, lit: Double) -> some View {
        switch role {
        case .letter(let character), .symbol(let character):
            Text(String(character))
                .font(.system(size: 16 * Self.scale, weight: .medium))
                .foregroundStyle(Palette.ink.opacity(0.86 + 0.14 * lit))
                .shadow(color: .white.opacity(0.75 * lit), radius: 3)
                .shadow(color: Palette.trailEnd.opacity(0.6 * lit), radius: 7)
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

    private var suggestions: some View {
        let words = demo.readings
        let shown = Easing.segment(frame.effect, 0.35, 0.85)
        return HStack(spacing: 0) {
            ForEach(Array(Self.suggestionOrder.enumerated()), id: \.element) { position, index in
                if position > 0 {
                    Rectangle()
                        .fill(.white.opacity(words.isEmpty ? 0 : 0.08 * shown))
                        .frame(width: 0.6, height: 12 * Self.scale)
                }
                Text(index < words.count ? words[index] : "")
                    .font(.system(size: 13 * Self.scale, weight: index == 0 ? .semibold : .regular))
                    .foregroundStyle(index == 0 ? Palette.primaryText : Palette.secondaryText)
                    .lineLimit(1)
                    .blur(radius: 3 * (1 - shown))
                    .offset(y: 3 * (1 - shown))
                    .opacity(shown)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 4 * Self.scale)
    }
}
