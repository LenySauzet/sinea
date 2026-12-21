import SwiftUI

struct DoubtMark: View {
    private static let thickness: CGFloat = 1.3

    var body: some View {
        Line()
            .stroke(Palette.trailEnd.opacity(0.75), style: StrokeStyle(lineWidth: Self.thickness, lineCap: .round, dash: [0.1, 3.2]))
            .frame(height: Self.thickness)
            .offset(y: 1)
    }

    private nonisolated struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            Path { path in
                path.move(to: CGPoint(x: rect.minX + 1, y: rect.midY))
                path.addLine(to: CGPoint(x: rect.maxX - 1, y: rect.midY))
            }
        }
    }
}
