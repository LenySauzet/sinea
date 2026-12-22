import SwiftUI

nonisolated struct RibbonFlourish: Shape {
    static let course: [CGPoint] = [
        CGPoint(x: -0.12, y: 0.92), CGPoint(x: 0.06, y: 0.7), CGPoint(x: 0.24, y: 0.36), CGPoint(x: 0.3, y: 0.1),
        CGPoint(x: 0.22, y: -0.02), CGPoint(x: 0.12, y: 0.12), CGPoint(x: 0.14, y: 0.48), CGPoint(x: 0.3, y: 0.8),
        CGPoint(x: 0.5, y: 0.9), CGPoint(x: 0.64, y: 0.66), CGPoint(x: 0.72, y: 0.3), CGPoint(x: 0.7, y: 0.08),
        CGPoint(x: 0.6, y: 0.08), CGPoint(x: 0.56, y: 0.34), CGPoint(x: 0.66, y: 0.74), CGPoint(x: 0.86, y: 0.92),
        CGPoint(x: 1.02, y: 0.7), CGPoint(x: 1.1, y: 0.4),
    ]

    func path(in rect: CGRect) -> Path {
        let points = Self.course.map { CGPoint(x: rect.minX + $0.x * rect.width, y: rect.minY + $0.y * rect.height) }
        var path = Path()
        path.move(to: points[0])
        for index in 0..<(points.count - 1) {
            let previous = points[max(index - 1, 0)]
            let start = points[index]
            let end = points[index + 1]
            let next = points[min(index + 2, points.count - 1)]
            path.addCurve(
                to: end,
                control1: CGPoint(x: start.x + (end.x - previous.x) / 6, y: start.y + (end.y - previous.y) / 6),
                control2: CGPoint(x: end.x - (next.x - start.x) / 6, y: end.y - (next.y - start.y) / 6))
        }
        return path
    }
}
