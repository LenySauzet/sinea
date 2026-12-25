import ImageIO
import SwiftUI

final class ExposureCache {
    struct Key: Hashable {
        let mood: Mood
        var motif = Motif.silk
        let width: Int
        let height: Int
        let scale: Int
        let ribbons: Int
    }

    static let shared = ExposureCache()

    private var images: [Key: CGImage] = [:]
    private var pending: [Key: Task<CGImage?, Never>] = [:]
    private var photos: [URL: CGImage] = [:]
    private var unreadable: Set<URL> = []

    func cached(_ key: Key) -> CGImage? {
        images[key]
    }

    func image(for key: Key) async -> CGImage? {
        if let image = images[key] { return image }
        if let task = pending[key] { return await task.value }
        let task = Task<CGImage?, Never> {
            await Task.yield()
            let renderer = ImageRenderer(
                content: ExposureArt(mood: key.mood, motif: key.motif, ribbons: key.ribbons).frame(
                    width: CGFloat(key.width), height: CGFloat(key.height)))
            renderer.scale = CGFloat(key.scale)
            return renderer.cgImage
        }
        pending[key] = task
        let image = await task.value
        pending[key] = nil
        images[key] = image
        return image
    }

    func cachedPhoto(_ url: URL) -> CGImage? {
        photos[url]
    }

    func isUnreadable(_ url: URL) -> Bool {
        unreadable.contains(url)
    }

    func photo(at url: URL) async -> CGImage? {
        if let photo = photos[url] { return photo }
        guard !unreadable.contains(url) else { return nil }
        guard let photo = await Self.decode(url) else {
            unreadable.insert(url)
            return nil
        }
        photos[url] = photo
        return photo
    }

    @concurrent
    private nonisolated static func decode(_ url: URL) async -> CGImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceThumbnailMaxPixelSize: 2_400,
            kCGImageSourceCreateThumbnailWithTransform: true,
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }
}
