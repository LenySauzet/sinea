import SwiftUI

struct MiniWidget: View {
    private static let pill = CGSize(width: 46, height: 10)
    private static let panel = CGSize(width: 176, height: 36)

    let morph: Double
    var opacity = 1.0

    var body: some View {
        let m = CGFloat(morph)
        let width = Self.pill.width + (Self.panel.width - Self.pill.width) * m
        let height = Self.pill.height + (Self.panel.height - Self.pill.height) * m
        let radius = height / 2 + (9 - Self.panel.height / 2) * m
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        shape
            .fill(Color(hex: 0x15151F))
            .overlay(shape.strokeBorder(.white.opacity(0.12 + 0.1 * (1 - m)), lineWidth: 0.75))
            .overlay {
                VStack(spacing: 2.5) {
                    ForEach(0..<3, id: \.self) { row in
                        HStack(spacing: 2.5) {
                            ForEach(0..<(10 - row), id: \.self) { _ in
                                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                                    .fill(.white.opacity(0.16))
                                    .frame(width: 12, height: 7)
                            }
                        }
                    }
                }
                .scaleEffect(0.85 + 0.15 * m)
                .opacity(Easing.segment(morph, 0.45, 1))
            }
            .frame(width: width, height: height)
            .frame(height: Self.panel.height)
            .opacity(opacity)
    }
}
