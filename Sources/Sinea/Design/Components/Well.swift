import SwiftUI

struct Well<Content: View>: View {
    var cornerRadius = Radius.stage
    @ViewBuilder let content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous).fill(Palette.Surface.well))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous).strokeBorder(Palette.surfaceStroke, lineWidth: 1))
            .environment(\.colorScheme, .dark)
    }
}
