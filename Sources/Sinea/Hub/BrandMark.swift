import AppKit
import SwiftUI

struct BrandMark: View {
    static var source = load(from: .main)

    var size = Metrics.Hub.brandMark

    var body: some View {
        Image(nsImage: Self.image(size: size))
            .renderingMode(.template)
            .foregroundStyle(Palette.Ink.primary)
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }

    static func load(from bundle: Bundle) -> NSImage? {
        bundle.url(forResource: "SineaMark", withExtension: "pdf", subdirectory: "Brand").flatMap(NSImage.init(contentsOf:))
    }

    private static func image(size: CGFloat) -> NSImage {
        let image = NSImage(size: CGSize(width: size, height: size), flipped: false) { rect in
            source?.draw(in: rect)
            return true
        }
        image.isTemplate = true
        return image
    }
}
