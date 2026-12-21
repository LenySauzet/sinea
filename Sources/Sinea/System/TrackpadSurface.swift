import Foundation
import SineaCore

struct TrackpadFrame: Sendable {
    let fingers: [Point]
    let time: Double
}

final class TrackpadSurface {
    private static weak var active: TrackpadSurface?

    var onFrame: ((TrackpadFrame) -> Void)?

    private var deviceList: CFArray?
    private var devices: [UnsafeMutableRawPointer] = []
    private var lastFingerCount = 0

    static var deviceCount: Int? {
        guard let framework = MultitouchFramework.shared else { return nil }
        return framework.deviceList().map(CFArrayGetCount) ?? 0
    }

    var isReading: Bool {
        !devices.isEmpty
    }

    func start() {
        guard devices.isEmpty, let framework = MultitouchFramework.shared, let list = framework.deviceList() else { return }
        Self.active = self
        deviceList = list
        devices = MultitouchFramework.devices(in: list)
        for device in devices {
            framework.register(device, contactCallback)
            framework.start(device, 0)
        }
    }

    func stop() {
        guard let framework = MultitouchFramework.shared else { return }
        for device in devices {
            framework.unregister(device, contactCallback)
            framework.stop(device)
        }
        devices = []
        deviceList = nil
        lastFingerCount = 0
        if Self.active === self { Self.active = nil }
    }

    fileprivate nonisolated static func deliver(_ frame: TrackpadFrame) {
        DispatchQueue.main.async {
            MainActor.assumeIsolated { active?.receive(frame) }
        }
    }

    private func receive(_ frame: TrackpadFrame) {
        guard !frame.fingers.isEmpty || lastFingerCount > 0 else { return }
        lastFingerCount = frame.fingers.count
        onFrame?(frame)
    }
}

private typealias ContactCallback = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, Int32, Double, Int32) -> Int32

private let contactCallback: ContactCallback = { _, touches, count, timestamp, _ in
    let fingers =
        touches.map { touches in
            (0..<Int(count)).filter { TouchLayout.isTouching(at: $0, in: touches) }.map { TouchLayout.position(at: $0, in: touches) }
        } ?? []
    TrackpadSurface.deliver(TrackpadFrame(fingers: fingers, time: timestamp))
    return 0
}

private enum TouchLayout {
    static let stride = 96
    static let state = 20
    static let normalizedX = 32
    static let normalizedY = 36
    static let touchingStates: ClosedRange<Int32> = 3...5

    static func position(at index: Int, in touches: UnsafeMutableRawPointer) -> Point {
        let touch = touches + index * stride
        return Point(touch.load(fromByteOffset: normalizedX, as: Float.self), touch.load(fromByteOffset: normalizedY, as: Float.self))
    }

    static func isTouching(at index: Int, in touches: UnsafeMutableRawPointer) -> Bool {
        touchingStates.contains(touches.load(fromByteOffset: index * stride + state, as: Int32.self))
    }
}

private struct MultitouchFramework {
    static let shared = MultitouchFramework()

    private let createList: @convention(c) () -> Unmanaged<CFMutableArray>?
    let register: @convention(c) (UnsafeMutableRawPointer, ContactCallback) -> Void
    let unregister: @convention(c) (UnsafeMutableRawPointer, ContactCallback) -> Void
    let start: @convention(c) (UnsafeMutableRawPointer, Int32) -> Void
    let stop: @convention(c) (UnsafeMutableRawPointer) -> Void

    private init?() {
        guard
            let handle = dlopen("/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport", RTLD_NOW),
            let createList = dlsym(handle, "MTDeviceCreateList"),
            let register = dlsym(handle, "MTRegisterContactFrameCallback"),
            let unregister = dlsym(handle, "MTUnregisterContactFrameCallback"),
            let start = dlsym(handle, "MTDeviceStart"),
            let stop = dlsym(handle, "MTDeviceStop")
        else { return nil }
        self.createList = unsafeBitCast(createList, to: (@convention(c) () -> Unmanaged<CFMutableArray>?).self)
        self.register = unsafeBitCast(register, to: (@convention(c) (UnsafeMutableRawPointer, ContactCallback) -> Void).self)
        self.unregister = unsafeBitCast(unregister, to: (@convention(c) (UnsafeMutableRawPointer, ContactCallback) -> Void).self)
        self.start = unsafeBitCast(start, to: (@convention(c) (UnsafeMutableRawPointer, Int32) -> Void).self)
        self.stop = unsafeBitCast(stop, to: (@convention(c) (UnsafeMutableRawPointer) -> Void).self)
    }

    func deviceList() -> CFArray? {
        createList()?.takeRetainedValue()
    }

    static func devices(in list: CFArray) -> [UnsafeMutableRawPointer] {
        (0..<CFArrayGetCount(list)).compactMap { index in
            CFArrayGetValueAtIndex(list, index).map { UnsafeMutableRawPointer(mutating: $0) }
        }
    }
}
