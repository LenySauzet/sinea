import AppKit

struct MenuBarIcon {
    static let resourceName = "SineaMenuBarTemplate"
    static let attentionResourceName = "SineaMenuBarAttentionTemplate"

    let normal: NSImage
    let paused: NSImage
    let attention: NSImage
    let pausedAttention: NSImage

    init(bundle: Bundle = .main) {
        normal = Self.load(Self.resourceName, from: bundle, description: "Sinea")
        attention = Self.load(Self.attentionResourceName, from: bundle, description: "Sinea, needs attention")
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

    private static func load(_ name: String, from bundle: Bundle, description: String) -> NSImage {
        let size = Metrics.MenuBarIcon.canvas
        let reps = ["", "@2x"].compactMap { suffix in
            bundle.url(forResource: name + suffix, withExtension: "png", subdirectory: "MenuBar").flatMap { NSImageRep(contentsOf: $0) }
        }
        let image: NSImage
        if reps.isEmpty {
            image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: nil) ?? NSImage(size: size)
        } else {
            image = NSImage(size: size)
            for rep in reps {
                rep.size = size
                image.addRepresentation(rep)
            }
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
