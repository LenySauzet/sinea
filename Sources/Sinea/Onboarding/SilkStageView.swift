import AppKit
import CoreImage.CIFilterBuiltins
import QuartzCore
import SwiftUI

final class SilkStageView: NSView {
    private static let breathPeriod = 9.0
    private static let breathLow: Float = 0.72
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
        didSet { if reducesMotion != oldValue { applyMotion() } }
    }

    var isMoving = true {
        didSet { if isMoving != oldValue { applyPause() } }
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
        applyMotion()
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

    private func applyMotion() {
        for silk in SilkLayer.allCases {
            let plate = plates[silk]!
            plate.removeAnimation(forKey: "driftX")
            plate.removeAnimation(forKey: "driftY")
            plate.removeAnimation(forKey: "breath")
            guard !reducesMotion else { continue }
            if let drift = silk.drift {
                plate.add(
                    Self.sway("transform.translation.x", by: drift.amplitude.width, period: drift.period, phase: drift.phase),
                    forKey: "driftX")
                plate.add(
                    Self.sway("transform.translation.y", by: drift.amplitude.height, period: drift.period / 0.8, phase: drift.phase + 0.25),
                    forKey: "driftY")
            }
            if silk.breathes {
                let breath = CABasicAnimation(keyPath: "opacity")
                breath.fromValue = Self.breathLow
                breath.toValue = 1
                breath.duration = Self.breathPeriod / 2
                breath.autoreverses = true
                breath.repeatCount = .infinity
                breath.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                plate.add(breath, forKey: "breath")
            }
        }
        applyPause()
    }

    private static func sway(_ keyPath: String, by amplitude: CGFloat, period: Double, phase: Double) -> CABasicAnimation {
        let sway = CABasicAnimation(keyPath: keyPath)
        sway.fromValue = -amplitude
        sway.toValue = amplitude
        sway.duration = period / 2
        sway.autoreverses = true
        sway.repeatCount = .infinity
        sway.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        sway.timeOffset = phase * period
        return sway
    }

    private func applyPause() {
        let now = CACurrentMediaTime()
        if isMoving, stage.speed == 0 {
            let paused = stage.timeOffset
            stage.speed = 1
            stage.timeOffset = 0
            stage.beginTime = 0
            stage.beginTime = stage.convertTime(now, from: nil) - paused
        } else if !isMoving, stage.speed != 0 {
            stage.timeOffset = stage.convertTime(now, from: nil)
            stage.speed = 0
        }
    }
}
