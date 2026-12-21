import AppKit
import SwiftUI
import Testing

@testable import Sinea

struct ExposureArtTests {
    @Test func platesAreDeterministicPerMood() {
        #expect(pixels(.tide) == pixels(.tide))
        #expect(pixels(.tide) != pixels(.ember))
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

    private func pixels(_ mood: Mood) -> Data? {
        let renderer = ImageRenderer(content: ExposureArt(mood: mood, ribbons: 14).frame(width: 60, height: 40))
        renderer.scale = 1
        return renderer.cgImage.flatMap { NSBitmapImageRep(cgImage: $0).representation(using: .png, properties: [:]) }
    }
}
