import SwiftUI

struct KeyGlyph: View {
    enum Content {
        case text(String)
        case symbol(String)
    }

    let content: Content
    var isProminent = false

    var body: some View {
        Group {
            switch content {
            case .text(let text): Text(text)
            case .symbol(let name): Image(systemName: name)
            }
        }
        .font(.system(size: 10, weight: .semibold))
        .foregroundStyle(isProminent ? Palette.inkInverse : Palette.primaryText)
        .padding(.horizontal, 7)
        .frame(minWidth: 26, minHeight: Metrics.pillSlotHeight - Metrics.pillInset * 2)
        .background(Capsule(style: .continuous).fill(isProminent ? Palette.ink : Color.white.opacity(0.1)))
        .animation(Motion.quick, value: isProminent)
    }
}
