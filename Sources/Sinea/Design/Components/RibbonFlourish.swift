import SwiftUI

nonisolated struct RibbonFlourish: Shape {
    static let scale: CGFloat = 1.15
    static let weight: CGFloat = 0.15

    var advance: CGFloat = 0.5
    var sway: CGFloat = 0.48
    var rise: CGFloat = 0.55
    var slant: CGFloat = 0.7
    var heading = Angle.degrees(-28)
    var anchor = UnitPoint(x: 0.5, y: 0.55)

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
