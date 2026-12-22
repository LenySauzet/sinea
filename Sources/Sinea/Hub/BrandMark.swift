import AppKit
import SwiftUI

struct BrandMark: View {
    static var light = load("SineaMark", from: .main)
    static var dark = load("SineaMarkDark", from: .main)

    var size = Metrics.Hub.brandMark
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Group {
            if let image = colorScheme == .dark ? Self.dark : Self.light {
                Image(nsImage: image)
                    .resizable()
                    .renderingMode(.template)
                    .interpolation(.high)
            }
        }
        .foregroundStyle(Palette.Ink.primary)
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    static func load(_ name: String, from bundle: Bundle) -> NSImage? {
        bundle.url(forResource: name, withExtension: "png", subdirectory: "Brand").flatMap(NSImage.init(contentsOf:))
    }
}
