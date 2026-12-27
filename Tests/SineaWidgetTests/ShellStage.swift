import AppKit
import CoreText
import SwiftUI

@testable import Sinea

enum ShellStage {
    nonisolated static let output = WidgetStage.output
    static let plates = (try? PlateBundle.local()) ?? .main
    static let fonts = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Resources/Fonts")
    private static let registersFonts: Void = {
        let files = (try? FileManager.default.contentsOfDirectory(at: fonts, includingPropertiesForKeys: nil)) ?? []
        for file in files where file.pathExtension == "ttf" {
            CTFontManagerRegisterFontsForURL(file as CFURL, .process, nil)
        }
    }()

    static func registerFonts() {
        registersFonts
        if BrandMark.light == nil { BrandMark.light = BrandMark.load("SineaMark", from: MenuBarIconTests.resources) }
        if BrandMark.dark == nil { BrandMark.dark = BrandMark.load("SineaMarkDark", from: MenuBarIconTests.resources) }
    }

    static func film(_ window: NSWindow, _ name: String, dark: Bool, settle: Duration = .milliseconds(900)) async {
        _ = NSApplication.shared
        registerFonts()
        window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        window.setFrameOrigin(NSPoint(x: -9000, y: -9000))
        window.orderFrontRegardless()
        try? await Task.sleep(for: settle)
        guard let frame = window.contentView?.superview else { return }
        await untilStill(frame)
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

    static func snapshot(_ content: some View, size: CGSize, _ name: String, dark: Bool, settle: Duration = .milliseconds(700)) async {
        _ = NSApplication.shared
        registerFonts()
        let view = NSHostingView(rootView: content.frame(width: size.width, height: size.height).environment(\.plateBundle, plates))
        let window = NSWindow(contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless], backing: .buffered, defer: false)
        window.contentView = view
        window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        window.setFrameOrigin(NSPoint(x: -9000, y: -9000))
        window.orderFrontRegardless()
        try? await Task.sleep(for: settle)
        await untilStill(view)
        view.layoutSubtreeIfNeeded()
        let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: Int(size.width) * 2, pixelsHigh: Int(size.height) * 2, bitsPerSample: 8, samplesPerPixel: 4,
            hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        rep.size = size
        view.cacheDisplay(in: view.bounds, to: rep)
        write(rep, "\(name)-\(dark ? "dark" : "light")")
        window.orderOut(nil)
    }

    static func window(_ content: some View, title: String) -> NSWindow {
        let hosting = NSHostingController(rootView: content.environment(\.plateBundle, plates))
        hosting.sceneBridgingOptions = [.toolbars, .title]
        let window = NSWindow(contentViewController: hosting)
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.title = title
        window.isReleasedWhenClosed = false
        return window
    }

    static func untilStill(_ view: NSView, every interval: Duration = .milliseconds(80), atMost attempts: Int = 20) async {
        guard output != nil else { return }
        func pixels() -> Data? {
            view.layoutSubtreeIfNeeded()
            let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
            view.cacheDisplay(in: view.bounds, to: rep)
            return rep.tiffRepresentation
        }
        var previous = pixels()
        for _ in 0..<attempts {
            try? await Task.sleep(for: interval)
            let current = pixels()
            if current == previous { return }
            previous = current
        }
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
