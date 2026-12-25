import SineaCore
import SwiftUI

struct ExposureArt: View {
    let mood: Mood
    var motif = Motif.silk
    var ribbons = 46
    var drift = 0.0

    var body: some View {
        ZStack {
            MeshGradient(width: 3, height: 4, points: meshPoints, colors: mood.mesh.map { Color(hex: $0) }, smoothsColors: true)
            Canvas { context, size in motif.draw(in: &context, size: size, mood: mood, ribbons: ribbons) }
            RadialGradient(colors: [.white.opacity(0.07), .clear], center: UnitPoint(x: 0.2, y: 0), startRadius: 0, endRadius: 500)
                .blendMode(.softLight)
            if let grain = FilmGrain.tile {
                Image(decorative: grain, scale: 2)
                    .resizable(resizingMode: .tile)
                    .blendMode(.overlay)
            }
        }
        .drawingGroup()
        .accessibilityHidden(true)
    }

    private var meshPoints: [SIMD2<Float>] {
        var generator = SeededGenerator(seed: mood.seed)
        var points: [SIMD2<Float>] = []
        for row in 0..<4 {
            for column in 0..<3 {
                let isEdgeX = column == 0 || column == 2
                let isEdgeY = row == 0 || row == 3
                let phase = Double(row * 3 + column)
                let jitterX =
                    isEdgeX ? 0 : Float.random(in: -0.18..<0.18, using: &generator) + Float(0.02 * sin(2 * .pi * (drift + phase / 7)))
                let jitterY =
                    isEdgeY ? 0 : Float.random(in: -0.08..<0.08, using: &generator) + Float(0.02 * cos(2 * .pi * (drift + phase / 5)))
                points.append(SIMD2(Float(column) / 2 + jitterX, Float(row) / 3 + jitterY))
            }
        }
        return points
    }
}
