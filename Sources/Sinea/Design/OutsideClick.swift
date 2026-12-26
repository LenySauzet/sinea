import AppKit
import SwiftUI

struct OutsideClick: ViewModifier {
    let action: () -> Void
    @State private var frame = CGRect.null
    @State private var window: NSWindow?
    @State private var monitor: Any?

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGRect.self) {
                $0.frame(in: .global)
            } action: {
                frame = $0
            }
            .background(WindowReader(window: $window))
            .onAppear(perform: install)
            .onDisappear(perform: uninstall)
    }

    private func install() {
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) {
            [frame = $frame, window = $window] event in
            if let host = window.wrappedValue, event.window === host, let content = host.contentView {
                let point = CGPoint(x: event.locationInWindow.x, y: content.bounds.height - event.locationInWindow.y)
                if !frame.wrappedValue.contains(point) { action() }
            }
            return event
        }
    }

    private func uninstall() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
    }
}

extension View {
    func onClickOutside(_ action: @escaping () -> Void) -> some View {
        modifier(OutsideClick(action: action))
    }
}
