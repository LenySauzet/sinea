import AppKit

struct MenuBarIcon {
    static let resourceName = "SineaMenuBar"
    static let attentionResourceName = "SineaMenuBarAttention"

    let normal: NSImage
    let paused: NSImage
    let attention: NSImage
    let pausedAttention: NSImage

    init(bundle: Bundle = .main) {
        normal = Self.adaptive(Self.resourceName, from: bundle, description: "Sinea")
        attention = Self.adaptive(Self.attentionResourceName, from: bundle, description: "Sinea, needs attention")
        paused = Self.dimmed(normal, description: "Sinea, paused")
        pausedAttention = Self.dimmed(attention, description: "Sinea, paused, needs attention")
    }

    func image(isPaused: Bool, needsAttention: Bool = false) -> NSImage {
        switch (isPaused, needsAttention) {
        case (false, false): normal
        case (true, false): paused
        case (false, true): attention
        case (true, true): pausedAttention
        }
    }

    static func variant(_ name: String, dark: Bool, from bundle: Bundle) -> NSImage {
        let size = Metrics.MenuBarIcon.canvas
        let file = name + (dark ? "Dark" : "") + "Template"
        let reps = ["", "@2x"].compactMap { suffix in
            bundle.url(forResource: file + suffix, withExtension: "png", subdirectory: "MenuBar").flatMap { NSImageRep(contentsOf: $0) }
        }
        guard !reps.isEmpty else { return NSImage(systemSymbolName: "keyboard", accessibilityDescription: nil) ?? NSImage(size: size) }
        let image = NSImage(size: size)
        for rep in reps {
            rep.size = size
            image.addRepresentation(rep)
        }
        return image
    }

    private static func adaptive(_ name: String, from bundle: Bundle, description: String) -> NSImage {
        let light = variant(name, dark: false, from: bundle)
        let dark = variant(name, dark: true, from: bundle)
        let image = NSImage(size: Metrics.MenuBarIcon.canvas, flipped: false) { rect in
            let isDark = NSAppearance.currentDrawing().bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            (isDark ? dark : light).draw(in: rect)
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = description
        return image
    }

    private static func dimmed(_ image: NSImage, description: String) -> NSImage {
        let dimmed = NSImage(size: image.size, flipped: false) { rect in
            image.draw(in: rect, from: .zero, operation: .sourceOver, fraction: Metrics.MenuBarIcon.pausedOpacity)
            return true
        }
        dimmed.isTemplate = true
        dimmed.accessibilityDescription = description
        return dimmed
    }
}
