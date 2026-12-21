import AppKit
import SwiftUI
import Testing

@testable import Sinea

struct ExposureArtTests {
    @Test func platesAreDeterministicPerMood() throws {
        let tide = try #require(pixels(.tide))
        #expect(difference(tide, try #require(pixels(.tide))) < 0.5)
        #expect(difference(tide, try #require(pixels(.ember))) > 5)
    }

    @Test func cacheReturnsTheSamePlate() async {
        let key = ExposureCache.Key(mood: .ink, width: 60, height: 40, scale: 1, ribbons: 14)
        let cache = ExposureCache()
        let first = await cache.image(for: key)
        #expect(first != nil)
        #expect(cache.cached(key) === first)
        #expect(await cache.image(for: key) === first)
    }

    @Test func grainIsAFixedTile() {
        #expect(FilmGrain.tile?.width == FilmGrain.tileSize)
    }

    private func pixels(_ mood: Mood) -> [UInt8]? {
        let renderer = ImageRenderer(content: ExposureArt(mood: mood, ribbons: 14).frame(width: 60, height: 40))
        renderer.scale = 1
        guard let image = renderer.cgImage else { return nil }
        let width = image.width
        let height = image.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
            guard
                let context = CGContext(
                    data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                    space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        return drawn ? bytes : nil
    }

    private func difference(_ first: [UInt8], _ second: [UInt8]) -> Double {
        guard first.count == second.count, !first.isEmpty else { return .infinity }
        let total = zip(first, second).reduce(0) { $0 + abs(Int($1.0) - Int($1.1)) }
        return Double(total) / Double(first.count)
    }
}
