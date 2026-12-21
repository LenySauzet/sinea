import CoreGraphics
import Foundation

final class EventTap {
    typealias Filter = @MainActor (CGEventType, CGEvent) -> Bool

    private let location: CGEventTapLocation
    private let events: CGEventMask
    private let passes: Filter
    private var port: CFMachPort?
    private var isEnabled = false

    init(location: CGEventTapLocation, events: [CGEventType], passes: @escaping Filter) {
        self.location = location
        self.events = events.reduce(CGEventMask(0)) { $0 | CGEventMask(1) << $1.rawValue }
        self.passes = passes
    }

    isolated deinit {
        if let port { CFMachPortInvalidate(port) }
    }

    func enable() {
        isEnabled = true
        if port == nil { install() }
        if let port { CGEvent.tapEnable(tap: port, enable: true) }
    }

    func disable() {
        isEnabled = false
        if let port { CGEvent.tapEnable(tap: port, enable: false) }
    }

    private func install() {
        port = CGEvent.tapCreate(
            tap: location,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: events,
            callback: { _, type, event, context in
                guard let context else { return Unmanaged.passUnretained(event) }
                let tap = Unmanaged<EventTap>.fromOpaque(context).takeUnretainedValue()
                let passes = MainActor.assumeIsolated { tap.receive(type, event) }
                return passes ? Unmanaged.passUnretained(event) : nil
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        )
        guard let port else { return }
        CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, port, 0), .commonModes)
    }

    private func receive(_ type: CGEventType, _ event: CGEvent) -> Bool {
        guard type != .tapDisabledByTimeout, type != .tapDisabledByUserInput else {
            if isEnabled, let port { CGEvent.tapEnable(tap: port, enable: true) }
            return true
        }
        return passes(type, event)
    }
}
