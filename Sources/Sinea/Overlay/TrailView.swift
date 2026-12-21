import SineaCore
import SwiftUI
import simd

struct TrailView: View {
    private static let glowOverflow: CGFloat = 32

    let trail: Trail?
    let scale: CGFloat

    var body: some View {
        TimelineView(.animation(paused: trail == nil)) { timeline in
            Canvas { context, _ in
                guard let trail else { return }
                context.translateBy(x: Self.glowOverflow, y: Self.glowOverflow)
                TrailRenderer(trail: trail, scale: scale, now: timeline.date).draw(in: context)
            }
        }
        .padding(-Self.glowOverflow)
        .allowsHitTesting(false)
    }
}

private struct TrailRenderer {
    private struct Sample {
        let location: CGPoint
        let date: Date
    }

    private struct Pass {
        let width: CGFloat
        let blur: CGFloat
        let opacity: Double
        let whiteness: Double
        let isAdditive: Bool
    }

    private static let lifetime = 0.55
    private static let endingDuration = 0.28
    private static let subdivisions = 6
    private static let relaxationPasses = 3
    private static let passes = [
        Pass(width: 22, blur: 14, opacity: 0.28, whiteness: 0, isAdditive: true),
        Pass(width: 8, blur: 4.5, opacity: 0.6, whiteness: 0.15, isAdditive: true),
        Pass(width: 3, blur: 0.6, opacity: 1, whiteness: 0.6, isAdditive: false),
    ]

    let trail: Trail
    let scale: CGFloat
    let now: Date

    func draw(in context: GraphicsContext) {
        let samples = smoothed()
        guard samples.count > 1 else { return }
        let ending = trail.ending.map { min(now.timeIntervalSince($0.date) / Self.endingDuration, 1) } ?? 0
        let isAccepted = trail.ending?.isAccepted ?? true
        let fade = (1 - ending) * (1 - ending)
        let segments = zip(samples, samples.dropFirst()).compactMap { previous, sample -> (Path, Double)? in
            let life = vitality(of: sample) * fade
            guard life > 0.01 else { return nil }
            var path = Path()
            path.move(to: previous.location)
            path.addLine(to: sample.location)
            return (path, life)
        }

        for pass in Self.passes {
            var layer = context
            layer.opacity = pass.opacity
            if pass.isAdditive { layer.blendMode = .plusLighter }
            layer.drawLayer { inner in
                if pass.blur > 0 { inner.addFilter(.blur(radius: pass.blur)) }
                for (path, life) in segments {
                    let color = isAccepted ? color(at: life, whiteness: pass.whiteness * life * life) : Palette.trailMuted
                    inner.stroke(
                        path, with: .color(color), style: StrokeStyle(lineWidth: max(pass.width * CGFloat(life), 0.3), lineCap: .round))
                }
            }
        }
    }

    private func vitality(of sample: Sample) -> Double {
        let remaining = max(1 - now.timeIntervalSince(sample.date) / Self.lifetime, 0)
        return pow(remaining, 1.2)
    }

    private func color(at progress: Double, whiteness: Double) -> Color {
        let scaled = min(max(progress, 0), 1) * Double(Palette.trailStrokeStops.count - 1)
        let index = min(Int(scaled), Palette.trailStrokeStops.count - 2)
        let tinted = simd_mix(
            Palette.trailStrokeStops[index], Palette.trailStrokeStops[index + 1], SIMD3(repeating: scaled - Double(index)))
        let mixed = simd_mix(tinted, SIMD3(repeating: 1), SIMD3(repeating: whiteness))
        return Color(red: mixed.x, green: mixed.y, blue: mixed.z)
    }

    private func smoothed() -> [Sample] {
        let raw = Self.relaxed(
            trail.marks.map {
                Sample(location: CGPoint(x: CGFloat($0.location.x) * scale, y: CGFloat($0.location.y) * scale), date: $0.date)
            })
        guard raw.count > 2 else { return raw }
        var samples = [raw[0]]
        for index in 0..<(raw.count - 1) {
            let p0 = raw[max(index - 1, 0)].location
            let p1 = raw[index]
            let p2 = raw[index + 1]
            let p3 = raw[min(index + 2, raw.count - 1)].location
            let span = p2.date.timeIntervalSince(p1.date)
            for step in 1...Self.subdivisions {
                let t = CGFloat(step) / CGFloat(Self.subdivisions)
                samples.append(
                    Sample(
                        location: Self.catmullRom(p0, p1.location, p2.location, p3, t: t),
                        date: p1.date.addingTimeInterval(span * Double(t))
                    ))
            }
        }
        return samples
    }

    private static func relaxed(_ samples: [Sample]) -> [Sample] {
        guard samples.count > 2 else { return samples }
        var locations = samples.map(\.location)
        for _ in 0..<relaxationPasses {
            locations = locations.indices.map { index in
                guard index > 0, index < locations.count - 1 else { return locations[index] }
                let previous = locations[index - 1]
                let next = locations[index + 1]
                let current = locations[index]
                return CGPoint(x: (previous.x + 2 * current.x + next.x) / 4, y: (previous.y + 2 * current.y + next.y) / 4)
            }
        }
        return zip(samples, locations).map { Sample(location: $1, date: $0.date) }
    }

    private static func catmullRom(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint, _ p3: CGPoint, t: CGFloat) -> CGPoint {
        let t2 = t * t
        let t3 = t2 * t
        func blend(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat) -> CGFloat {
            0.5 * (2 * b + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (-a + 3 * b - 3 * c + d) * t3)
        }
        return CGPoint(x: blend(p0.x, p1.x, p2.x, p3.x), y: blend(p0.y, p1.y, p2.y, p3.y))
    }
}
