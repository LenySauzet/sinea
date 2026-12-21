import Observation
import SwiftUI

@Observable
final class ToastHost {
    private(set) var current: Toast?
    @ObservationIgnored private var expiry: Task<Void, Never>?

    func show(_ toast: Toast) {
        current = toast
        scheduleExpiry()
    }

    func perform() {
        current?.action?.perform()
        dismiss()
    }

    func dismiss() {
        expiry?.cancel()
        current = nil
    }

    func hold(_ isHeld: Bool) {
        if isHeld {
            expiry?.cancel()
        } else {
            scheduleExpiry()
        }
    }

    private func scheduleExpiry() {
        expiry?.cancel()
        guard let toast = current else { return }
        expiry = Task { [weak self] in
            try? await Task.sleep(for: .seconds(toast.dwell))
            guard !Task.isCancelled, self?.current?.id == toast.id else { return }
            self?.current = nil
        }
    }
}
