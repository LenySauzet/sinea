import SwiftUI

final class ExposureCache {
    struct Key: Hashable {
        let mood: Mood
        let width: Int
        let height: Int
        let scale: Int
        let ribbons: Int
    }

    static let shared = ExposureCache()

    private var images: [Key: CGImage] = [:]
    private var pending: [Key: Task<CGImage?, Never>] = [:]

    func cached(_ key: Key) -> CGImage? {
        images[key]
    }

    func image(for key: Key) async -> CGImage? {
        if let image = images[key] { return image }
        if let task = pending[key] { return await task.value }
        let task = Task<CGImage?, Never> {
            await Task.yield()
            let renderer = ImageRenderer(
                content: ExposureArt(mood: key.mood, ribbons: key.ribbons).frame(width: CGFloat(key.width), height: CGFloat(key.height)))
            renderer.scale = CGFloat(key.scale)
            return renderer.cgImage
        }
        pending[key] = task
        let image = await task.value
        pending[key] = nil
        images[key] = image
        return image
    }
}
