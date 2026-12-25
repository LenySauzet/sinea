import SwiftUI

struct Monogram: View {
    let name: String
    let size: CGFloat

    var body: some View {
        Text(name.first.map { String($0).uppercased() } ?? "")
            .font(.system(size: size * 0.44, weight: .semibold))
            .foregroundStyle(Palette.Signal.accentText)
            .frame(width: size, height: size)
            .background(Circle().fill(Palette.Signal.accentWash))
            .overlay(Circle().strokeBorder(Palette.Signal.accent.opacity(0.25), lineWidth: 0.5))
            .accessibilityHidden(true)
    }
}
