import CoreGraphics
import SineaCore

nonisolated enum FilmGrain {
    static let tileSize = 192
    static let strength = 0.06
    static let tile: CGImage? = makeTile()

    private static func makeTile() -> CGImage? {
        let side = tileSize
        guard
            let context = CGContext(
                data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return nil }
        var generator = SeededGenerator(seed: 5)
        let dots = side * side / 12
        for _ in 0..<dots {
            let x = Double.random(in: 0..<Double(side), using: &generator)
            let y = Double.random(in: 0..<Double(side), using: &generator)
            let value = Double.random(in: 0..<1, using: &generator)
            let alpha = strength * 2 * abs(value - 0.5) * 2
            context.setFillColor(gray: value > 0.5 ? 1 : 0, alpha: alpha)
            context.fill(CGRect(x: x, y: y, width: 1.6, height: 1.6))
        }
        return context.makeImage()
    }
}
