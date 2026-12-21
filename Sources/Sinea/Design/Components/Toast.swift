import Foundation

struct Toast: Identifiable {
    struct Action {
        let title: String
        let perform: () -> Void
    }

    let id = UUID()
    let message: String
    var symbol = "checkmark.circle.fill"
    var action: Action?

    init(_ message: String, symbol: String = "checkmark.circle.fill", action: Action? = nil) {
        self.message = message
        self.symbol = symbol
        self.action = action
    }

    var dwell: Double {
        action == nil ? Motion.toastDwell : Motion.toastActionDwell
    }
}
