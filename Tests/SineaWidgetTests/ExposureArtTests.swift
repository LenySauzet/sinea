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

    @Test func everyPageHasItsOwnPlate() throws {
        #expect(Set(Plate.allCases.map(\.motif)).count == Plate.allCases.count)
        #expect(!Plate.allCases.map(\.motif).contains(.silk))
        let renders = try Plate.allCases.map { try #require(pixels($0.mood, motif: $0.motif)) }
        for (index, render) in renders.enumerated() {
            for other in renders[(index + 1)...] {
                #expect(difference(render, other) > 3)
            }
        }
    }

    @Test func plateUsesABundledPhotoWhenThereIsOne() async throws {
        let empty = try #require(try PlateBundle.empty())
        #expect(Plate.practice.photoURL(in: empty) == nil)
        let bundle = try #require(try PlateBundle.make(.practice))
        let url = try #require(Plate.practice.photoURL(in: bundle))
        #expect(url.lastPathComponent == "practice.jpg")
        #expect(Plate.home.photoURL(in: bundle) == nil)
        let cache = ExposureCache()
        let photo = await cache.photo(at: url)
        #expect(photo?.width == 1_200)
        #expect(cache.cachedPhoto(url) === photo)
        #expect(!cache.isUnreadable(url))
    }

    @Test func unreadablePhotoFallsBackToTheProceduralPlate() async throws {
        let bundle = try #require(try PlateBundle.make(.dictionary, contents: Data("not a picture".utf8)))
        let url = try #require(Plate.dictionary.photoURL(in: bundle))
        let cache = ExposureCache()
        #expect(await cache.photo(at: url) == nil)
        #expect(cache.isUnreadable(url))
        #expect(cache.cachedPhoto(url) == nil)
    }

    @Test func grainIsAFixedTile() {
        #expect(FilmGrain.tile?.width == FilmGrain.tileSize)
    }

    private func pixels(_ mood: Mood, motif: Motif = .silk) -> [UInt8]? {
        let renderer = ImageRenderer(content: ExposureArt(mood: mood, motif: motif, ribbons: 14).frame(width: 120, height: 40))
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
