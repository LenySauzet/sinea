import AppKit
import SwiftUI

@testable import Sinea

enum ShellStage {
    nonisolated static let output = WidgetStage.output

    static func film(_ window: NSWindow, _ name: String, dark: Bool, settle: Duration = .milliseconds(900)) async {
        _ = NSApplication.shared
        window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        window.setFrameOrigin(NSPoint(x: -9000, y: -9000))
        window.orderFrontRegardless()
        try? await Task.sleep(for: settle)
        guard let frame = window.contentView?.superview else { return }
        frame.layoutSubtreeIfNeeded()
        let base = frame.bitmapImageRepForCachingDisplay(in: frame.bounds)!
        frame.cacheDisplay(in: frame.bounds, to: base)
        let rep = frame.bitmapImageRepForCachingDisplay(in: frame.bounds)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        base.draw(in: frame.bounds)
        for glass in glassViews(in: frame) {
            let rect = glass.convert(glass.bounds, to: frame)
            let isPlatter = rect.height < 60
            (dark ? NSColor(white: isPlatter ? 0.24 : 0.16, alpha: 1) : NSColor(white: isPlatter ? 1 : 0.92, alpha: 1)).setFill()
            NSBezierPath(
                roundedRect: rect.insetBy(dx: isPlatter ? 0 : 8, dy: isPlatter ? 0 : 8), xRadius: isPlatter ? rect.height / 2 : 16,
                yRadius: isPlatter ? rect.height / 2 : 16
            ).fill()
            for selection in descendants(of: glass, named: "NSVisualEffectView") {
                (dark ? NSColor(white: 1, alpha: 0.1) : NSColor(white: 0, alpha: 0.08)).setFill()
                let rect = selection.convert(selection.bounds, to: frame)
                NSBezierPath(roundedRect: rect, xRadius: Radius.row, yRadius: Radius.row).fill()
            }
            for hosted in descendants(of: glass, named: "CellHostingView") + descendants(of: glass, named: "ToolbarItemHostingView") {
                draw(hosted, in: frame)
            }
        }
        descendants(of: frame, named: "_NSTheme").forEach { draw($0, in: frame) }
        NSGraphicsContext.restoreGraphicsState()
        write(rep, "\(name)-\(dark ? "dark" : "light")")
        window.orderOut(nil)
    }

    static func window(_ content: some View, title: String) -> NSWindow {
        let hosting = NSHostingController(rootView: content)
        hosting.sceneBridgingOptions = [.toolbars, .title]
        let window = NSWindow(contentViewController: hosting)
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.title = title
        window.isReleasedWhenClosed = false
        return window
    }

    static func write(_ rep: NSBitmapImageRep, _ name: String) {
        guard let output else { return }
        try? FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        try? rep.representation(using: .png, properties: [:])?.write(to: output.appending(path: "\(name).png"))
    }

    private static func draw(_ view: NSView, in frame: NSView) {
        let image = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
        view.cacheDisplay(in: view.bounds, to: image)
        image.draw(
            in: view.convert(view.bounds, to: frame), from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
    }

    private static func descendants(of view: NSView, named prefix: String) -> [NSView] {
        view.subviews.flatMap { subview -> [NSView] in
            String(describing: type(of: subview)).hasPrefix(prefix) ? [subview] : descendants(of: subview, named: prefix)
        }
    }

    private static func glassViews(in view: NSView) -> [NSGlassEffectView] {
        view.subviews.flatMap { subview -> [NSGlassEffectView] in
            if let glass = subview as? NSGlassEffectView { return [glass] }
            return glassViews(in: subview)
        }
    }
}
