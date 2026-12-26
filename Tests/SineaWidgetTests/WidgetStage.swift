import AppKit
import SineaCore
import SwiftUI

@testable import Sinea

final class WidgetStage {
    nonisolated static let output = ProcessInfo.processInfo.environment["SINEA_FRAMES"].map { URL(fileURLWithPath: $0, isDirectory: true) }
    static let words = "Je pensais à autre chose mais ça me va finalement merci beaucoup pour ton aide et à bientôt pour la suite du projet"
        .split(separator: " ").map(String.init)

    let overlay = OverlayModel()
    let typing: TypingState
    let view: NSHostingView<AnyView>
    let window: NSWindow
    private var sheet: [NSBitmapImageRep] = []

    init(height: CGFloat = 460) {
        _ = NSApplication.shared
        let settings = SettingsStore(defaults: UserDefaults(suiteName: "app.sinea.rehearsal")!)
        let typing = TypingState(layout: .make(settings.layout))
        self.typing = typing
        let size = CGSize(width: Metrics.windowWidth(typing.layout), height: height)
        overlay.draftMaximumHeight = Metrics.draftMaximumHeight(typing.layout, windowHeight: size.height)
        let actions = OverlayActions(
            toggle: {}, pointer: { _ in }, selectSuggestion: { _ in }, select: { _ in },
            placeCaret: { [typing] offset in
                guard let glide = typing.caretGlide else { return }
                let range = glide.selectionAnchor.map { min($0, offset)..<max($0, offset) } ?? offset..<offset
                if typing.draft.selection != range { typing.draft.select(range) }
            }, menu: { _ in [] }, followNotice: { _, _ in })
        view = NSHostingView(
            rootView: AnyView(
                OverlayView(overlay: overlay, typing: typing, settings: settings, actions: actions).background(Color(white: 0.3))))
        window = NSWindow(
            contentRect: NSRect(origin: CGPoint(x: -6000, y: -6000), size: size), styleMask: .borderless, backing: .buffered, defer: false)
        window.contentView = view
        window.orderFrontRegardless()
    }

    func open() async {
        overlay.isOpen = true
        await settle()
    }

    func settle(_ duration: Duration = .milliseconds(900)) async {
        try? await Task.sleep(for: duration)
        await ShellStage.untilStill(view)
    }

    func film(_ name: String, duration: Duration = .milliseconds(600), every interval: Duration = .milliseconds(40), change: () -> Void)
        async
    {
        sheet = [capture()]
        change()
        let clock = ContinuousClock()
        let end = clock.now + duration
        while clock.now < end {
            try? await Task.sleep(for: interval)
            sheet.append(capture())
        }
        write("\(name)-film")
    }

    func capture() -> NSBitmapImageRep {
        let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
        view.cacheDisplay(in: view.bounds, to: rep)
        return rep
    }

    func still(_ name: String) {
        sheet = [capture()]
        write(name)
    }

    private func write(_ name: String) {
        guard let output = Self.output, let first = sheet.first else { return }
        let scale = CGFloat(first.pixelsHigh) / view.bounds.height
        let panel = Metrics.panelSize(typing.layout, draftHeight: overlay.draftHeight)
        let top = view.bounds.height - Metrics.screenMargin - panel.height
        let width = panel.width + 40
        let crop = CGRect(
            x: (view.bounds.width - width) / 2 * scale, y: max(top - 70, 0) * scale, width: width * scale,
            height: (70 + Metrics.panelPadding + overlay.draftHeight + Metrics.suggestionHeight + 30) * scale)
        let columns = min(sheet.count, 3)
        let rows = (sheet.count + columns - 1) / columns
        let canvas = NSImage(size: NSSize(width: crop.width * CGFloat(columns) / 2, height: crop.height * CGFloat(rows) / 2))
        canvas.lockFocus()
        for (index, rep) in sheet.enumerated() {
            guard let image = rep.cgImage?.cropping(to: crop) else { continue }
            let column = index % columns
            let row = index / columns
            let origin = NSPoint(x: CGFloat(column) * crop.width / 2, y: canvas.size.height - CGFloat(row + 1) * crop.height / 2)
            NSImage(cgImage: image, size: NSSize(width: crop.width / 2, height: crop.height / 2)).draw(
                at: origin, from: .zero, operation: .sourceOver, fraction: 1)
            NSColor.red.setFill()
            NSRect(x: origin.x, y: origin.y, width: 1, height: crop.height / 2).fill()
        }
        canvas.unlockFocus()
        try? FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        let data = NSBitmapImageRep(data: canvas.tiffRepresentation!)!.representation(using: .png, properties: [:])!
        try? data.write(to: output.appending(path: "\(name).png"))
    }
}
