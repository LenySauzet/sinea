import AppKit
import SwiftUI

struct CopyButton: View {
    let text: String
    var name: String?
    @State private var isConfirming = false
    @State private var reset: Task<Void, Never>?
    @Environment(ToastHost.self) private var toasts: ToastHost?

    init(_ text: String, name: String? = nil) {
        self.text = text
        self.name = name
    }

    var body: some View {
        Button(action: copy) {
            Image(systemName: isConfirming ? "checkmark" : "doc.on.doc")
                .fontWeight(isConfirming ? .bold : .medium)
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(
            .icon(
                tint: isConfirming ? Palette.Signal.success : nil,
                wash: isConfirming ? Palette.Signal.success.opacity(0.14) : nil)
        )
        .richTooltip("Copy")
        .accessibilityLabel("Copy")
        .accessibilityValue(isConfirming ? "Copied" : "")
        .onDisappear { reset?.cancel() }
    }

    private func copy() {
        NSPasteboard.general.replaceContents(with: text)
        withAnimation(Motion.chip) { isConfirming = true }
        toasts?.show(Toast("Copied “\(name ?? text)”"))
        reset?.cancel()
        reset = Task {
            try? await Task.sleep(for: .seconds(Motion.copyConfirmation))
            guard !Task.isCancelled else { return }
            withAnimation(Motion.chip) { isConfirming = false }
        }
    }
}
