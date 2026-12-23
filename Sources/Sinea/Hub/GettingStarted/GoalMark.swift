import SwiftUI

struct GoalMark: View {
    static let size: CGFloat = 15

    let isDone: Bool
    var isHovered = false
    @State private var fill: Double
    @State private var stroke: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(isDone: Bool, isHovered: Bool = false) {
        self.isDone = isDone
        self.isHovered = isHovered
        _fill = State(initialValue: isDone ? 1 : 0)
        _stroke = State(initialValue: isDone ? 1 : 0)
    }

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(isHovered ? Palette.Signal.accent.opacity(0.7) : Palette.Ink.tertiary.opacity(0.55), lineWidth: 1.2)
                .opacity(1 - fill)
            Circle()
                .fill(Palette.Signal.accent)
                .scaleEffect(0.35 + 0.65 * fill)
                .opacity(fill)
            Check()
                .trim(from: 0, to: stroke)
                .stroke(Palette.Ink.onAccent, style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
                .padding(4.2)
        }
        .frame(width: Self.size, height: Self.size)
        .animation(Motion.hoverIn, value: isHovered)
        .onChange(of: isDone) { _, done in draw(done) }
        .accessibilityHidden(true)
    }

    private func draw(_ done: Bool) {
        guard done, !reduceMotion else {
            withAnimation(reduceMotion ? Motion.reduced : nil) {
                fill = done ? 1 : 0
                stroke = done ? 1 : 0
            }
            return
        }
        withAnimation(Motion.checkFill) { fill = 1 }
        withAnimation(Motion.checkStroke) { stroke = 1 }
    }

    private nonisolated struct Check: Shape {
        func path(in rect: CGRect) -> Path {
            Path { path in
                path.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.55))
                path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.38, y: rect.maxY - rect.height * 0.08))
                path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.12))
            }
        }
    }
}
