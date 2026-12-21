import SwiftUI

struct KeyChip: View {
    let label: String
    var role = TextRole.keycap
    var isLit = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(_ label: String, role: TextRole = .keycap, isLit: Bool = false) {
        self.label = label
        self.role = role
        self.isLit = isLit
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.keyChip, style: .continuous)
        Text(label)
            .textRole(role)
            .foregroundStyle(isLit ? Palette.Ink.onAccent : Palette.Ink.secondary)
            .padding(.horizontal, 6)
            .frame(minWidth: 22, minHeight: 22)
            .background(shape.fill(isLit ? Palette.Signal.accent : Palette.Surface.raised))
            .overlay(shape.strokeBorder(isLit ? .white.opacity(0.25) : Palette.Line.separator, lineWidth: 0.5))
            .overlay(alignment: .bottom) {
                shape.fill(.black.opacity(isLit ? 0 : 0.25))
                    .frame(height: 1.5)
                    .padding(.horizontal, 2)
                    .offset(y: 0.5)
                    .blendMode(.multiply)
            }
            .scaleEffect(isLit && !reduceMotion ? 0.94 : 1)
            .animation(Motion.adaptive(Motion.pressDown, reduceMotion: reduceMotion), value: isLit)
    }
}
