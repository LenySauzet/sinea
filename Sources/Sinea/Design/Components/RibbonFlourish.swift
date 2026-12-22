import SwiftUI

nonisolated struct RibbonFlourish: Shape {
    static let scale: CGFloat = 1.25
    static let weight: CGFloat = 0.17

    private let advance: CGFloat = 0.5
    private let sway: CGFloat = 0.5
    private let rise: CGFloat = 0.52
    private let slant: CGFloat = 0.15
    private let heading = Angle.degrees(20)
    private let anchor = UnitPoint(x: 0.5, y: 0.55)

    func path(in rect: CGRect) -> Path {
        let scale = rect.height * Self.scale
        let origin = CGPoint(x: rect.minX + anchor.x * rect.width, y: rect.minY + anchor.y * rect.height)
        let reach = ((rect.width / scale) / (2 * advance) + 4) * .pi
        let steps = 1400
        let cosine = cos(heading.radians)
        let sine = sin(heading.radians)
        var path = Path()
        for index in 0...steps {
            let t = -reach + 2 * reach * CGFloat(index) / CGFloat(steps)
            let y = -rise * cos(t)
            let x = advance * t / .pi - sway * sin(t) - slant * y
            let turned = CGPoint(x: x * cosine - y * sine, y: x * sine + y * cosine)
            let point = CGPoint(x: origin.x + turned.x * scale, y: origin.y + turned.y * scale)
            index == 0 ? path.move(to: point) : path.addLine(to: point)
        }
        return path
    }
}
