import SwiftUI

struct SineaMenuButton: View {
    let firstName: String?
    let items: () -> [MenuItem]

    var body: some View {
        MenuButton(alignsTrailing: true, items: items) {
            if let initial = firstName?.first {
                Text(String(initial).uppercased())
                    .font(.display(15))
                    .foregroundStyle(Palette.Signal.accentText)
                    .frame(width: Metrics.Titlebar.avatar, height: Metrics.Titlebar.avatar)
                    .background(Circle().fill(Palette.Signal.accentWash))
                    .overlay(Circle().strokeBorder(Palette.Signal.accent.opacity(0.25), lineWidth: 0.5))
            } else {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: Metrics.Hub.titlebarActionGlyph))
            }
        }
        .buttonStyle(.titlebar)
        .richTooltip("Sinea", alignment: .bottomTrailing)
        .accessibilityLabel("Sinea Menu")
    }
}
