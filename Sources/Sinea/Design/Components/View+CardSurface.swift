import SwiftUI

extension View {
    func cardSurface() -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
        return background(shape.fill(Palette.Surface.card))
            .clipShape(shape)
            .overlay(shape.strokeBorder(Palette.Line.hairline, lineWidth: 0.5))
    }
}
