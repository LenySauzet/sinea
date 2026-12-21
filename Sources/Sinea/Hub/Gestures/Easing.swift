import Foundation

nonisolated enum Easing {
    static func cubic(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x: Double) -> Double {
        guard x > 0 else { return 0 }
        guard x < 1 else { return 1 }
        var low = 0.0
        var high = 1.0
        var s = x
        for _ in 0..<40 {
            s = (low + high) / 2
            let bx = 3 * (1 - s) * (1 - s) * s * x1 + 3 * (1 - s) * s * s * x2 + s * s * s
            if bx < x { low = s } else { high = s }
        }
        return 3 * (1 - s) * (1 - s) * s * y1 + 3 * (1 - s) * s * s * y2 + s * s * s
    }

    static func flick(_ x: Double) -> Double { cubic(0.3, 0, 0, 1, x) }

    static func glide(_ x: Double) -> Double { cubic(0.4, 0, 0.3, 1, x) }

    static func settle(_ x: Double) -> Double { cubic(0.16, 1, 0.3, 1, x) }

    static func easeIn(_ x: Double) -> Double { cubic(0.42, 0, 1, 1, x) }

    static func easeInOut(_ x: Double) -> Double { cubic(0.42, 0, 0.58, 1, x) }

    static func spring(elapsed: Double, duration: Double, bounce: Double) -> Double {
        guard elapsed > 0 else { return 0 }
        let omega = 2 * Double.pi / duration
        let damping = 1 - bounce
        let damped = omega * (1 - damping * damping).squareRoot()
        let decay = exp(-damping * omega * elapsed)
        return 1 - decay * (cos(damped * elapsed) + damping * omega / damped * sin(damped * elapsed))
    }

    static func inverse(_ curve: (Double) -> Double, _ y: Double) -> Double {
        var low = 0.0
        var high = 1.0
        for _ in 0..<40 {
            let mid = (low + high) / 2
            if curve(mid) < y { low = mid } else { high = mid }
        }
        return (low + high) / 2
    }

    static func segment(_ t: Double, _ start: Double, _ end: Double) -> Double {
        clamp((t - start) / (end - start))
    }

    static func bump(_ x: Double) -> Double {
        sin(clamp(x) * .pi)
    }

    static func clamp(_ x: Double) -> Double {
        min(max(x, 0), 1)
    }
}
