import AppKit
import CoreImage.CIFilterBuiltins
import QuartzCore
import SwiftUI

final class SilkStageView: NSView {
    private static let shiftDuration = 1.6

    private let stage = CALayer()
    private let plates = Dictionary(uniqueKeysWithValues: SilkLayer.allCases.map { ($0, CALayer()) })
    private let grain = CALayer()
    private var builtSize = CGSize.zero
    private var builtScale: CGFloat = 0

    var depth: Double = 0 {
        didSet { if depth != oldValue { place(animated: !reducesMotion) } }
    }

    var reducesMotion = false {
        didSet { if reducesMotion != oldValue { place(animated: false) } }
    }

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.masksToBounds = true
        layer?.addSublayer(stage)
        for silk in SilkLayer.allCases {
            let plate = plates[silk]!
            plate.contentsGravity = .resize
            stage.addSublayer(plate)
        }
        grain.compositingFilter = CIFilter.overlayBlendMode()
        grain.opacity = Float(Metrics.Onboarding.silkGrain)
        layer?.addSublayer(grain)
    }

    required init?(coder: NSCoder) {
        nil
    }

    override var isFlipped: Bool { true }

    override func layout() {
        super.layout()
        build()
    }

    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        build()
    }

    private var displayScale: CGFloat {
        window?.backingScaleFactor ?? NSScreen.main?.backingScaleFactor ?? 2
    }

    private func build() {
        guard bounds.width > 0, bounds.height > 0, bounds.size != builtSize || displayScale != builtScale else { return }
        builtSize = bounds.size
        builtScale = displayScale
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        layer?.backgroundColor = NSColor(Palette.Silk.void).cgColor
        stage.frame = bounds
        grain.frame = bounds
        if let tile = FilmGrain.tile {
            let image = NSImage(cgImage: tile, size: NSSize(width: tile.width / 2, height: tile.height / 2))
            grain.backgroundColor = NSColor(patternImage: image).cgColor
        }
        for silk in SilkLayer.allCases {
            let key = SilkCache.Key(layer: silk, size: bounds.size, displayScale: displayScale)
            let plate = plates[silk]!
            plate.contents = SilkCache.shared.image(for: key)
            plate.contentsScale = key.scale
            plate.bounds = CGRect(x: 0, y: 0, width: key.width, height: key.height)
        }
        place(animated: false)
        CATransaction.commit()
    }

    private func position(of silk: SilkLayer) -> CGPoint {
        let shift = silk.shift(for: reducesMotion ? 2.5 : depth)
        return CGPoint(x: bounds.midX + shift.width, y: bounds.midY + shift.height)
    }

    private func place(animated: Bool) {
        for silk in SilkLayer.allCases {
            let plate = plates[silk]!
            let target = position(of: silk)
            if animated {
                let spring = CASpringAnimation(perceptualDuration: Self.shiftDuration, bounce: 0)
                spring.keyPath = "position"
                spring.fromValue = plate.presentation()?.position ?? plate.position
                spring.toValue = target
                spring.duration = spring.settlingDuration
                plate.add(spring, forKey: "shift")
            }
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            plate.position = target
            CATransaction.commit()
        }
    }

}
