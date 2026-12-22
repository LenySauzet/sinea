import AppKit
import Testing

@testable import Sinea

struct MenuBarIconTests {
    static let resources = Bundle(url: URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Resources"))!

    @Test func shipsLightAndDarkOneAndTwoTimesVariants() {
        let icon = MenuBarIcon(bundle: Self.resources)
        #expect(icon.normal.isTemplate && icon.paused.isTemplate)
        #expect(icon.normal.size == Metrics.MenuBarIcon.canvas)
        #expect(icon.normal.accessibilityDescription == "Sinea")
        for name in [MenuBarIcon.resourceName, MenuBarIcon.attentionResourceName] {
            for dark in [false, true] {
                let variant = MenuBarIcon.variant(name, dark: dark, from: Self.resources)
                #expect(Set(variant.representations.map(\.pixelsWide)) == [18, 36])
            }
        }
        #expect(coverage(icon.normal, appearance: .aqua) != coverage(icon.normal, appearance: .darkAqua))
    }

    @Test func shipsAnAttentionVariant() {
        let icon = MenuBarIcon(bundle: Self.resources)
        #expect(icon.attention.isTemplate && icon.pausedAttention.isTemplate)
        #expect(icon.image(isPaused: false, needsAttention: true) === icon.attention)
        #expect(coverage(icon.attention) != coverage(icon.normal))
        #expect(coverage(icon.image(isPaused: true, needsAttention: true)) < coverage(icon.attention) * 0.5)
    }

    @Test func dimsWhilePaused() {
        let icon = MenuBarIcon(bundle: Self.resources)
        #expect(coverage(icon.image(isPaused: true)) < coverage(icon.image(isPaused: false)) * 0.5)
    }

    private func coverage(_ image: NSImage, appearance: NSAppearance.Name = .aqua) -> Double {
        let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: 36, pixelsHigh: 36, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        rep.size = image.size
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        NSAppearance(named: appearance)!.performAsCurrentDrawingAppearance {
            image.draw(in: NSRect(origin: .zero, size: image.size))
        }
        NSGraphicsContext.restoreGraphicsState()
        var total = 0.0
        for x in 0..<36 {
            for y in 0..<36 { total += Double(rep.colorAt(x: x, y: y)?.alphaComponent ?? 0) }
        }
        return total
    }
}
