import AppKit

struct MenuBarIcon {
    static let resourceName = "SineaMenuBarTemplate"

    let normal: NSImage
    let paused: NSImage

    init(bundle: Bundle = .main) {
        let size = Metrics.MenuBarIcon.canvas
        let reps = ["", "@2x"].compactMap { suffix in
            bundle.url(forResource: Self.resourceName + suffix, withExtension: "png", subdirectory: "MenuBar")
                .flatMap { NSImageRep(contentsOf: $0) }
        }
        let normal: NSImage
        if reps.isEmpty {
            normal = NSImage(systemSymbolName: "keyboard", accessibilityDescription: nil) ?? NSImage(size: size)
        } else {
            normal = NSImage(size: size)
            for rep in reps {
                rep.size = size
                normal.addRepresentation(rep)
            }
        }
        normal.isTemplate = true
        normal.accessibilityDescription = "Sinea"
        let paused = NSImage(size: normal.size, flipped: false) { rect in
            normal.draw(in: rect, from: .zero, operation: .sourceOver, fraction: Metrics.MenuBarIcon.pausedOpacity)
            return true
        }
        paused.isTemplate = true
        paused.accessibilityDescription = "Sinea, paused"
        self.normal = normal
        self.paused = paused
    }

    func image(isPaused: Bool) -> NSImage {
        isPaused ? paused : normal
    }
}
