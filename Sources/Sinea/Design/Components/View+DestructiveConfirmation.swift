import SwiftUI

extension View {
    func destructiveConfirmation(_ confirmation: Binding<DestructiveConfirmation?>) -> some View {
        confirmationDialog(
            confirmation.wrappedValue?.title ?? "",
            isPresented: Binding(get: { confirmation.wrappedValue != nil }, set: { if !$0 { confirmation.wrappedValue = nil } }),
            titleVisibility: .visible,
            presenting: confirmation.wrappedValue
        ) { item in
            Button(item.verb, role: .destructive, action: item.perform)
            Button("Cancel", role: .cancel) {}
                .keyboardShortcut(.defaultAction)
        } message: { item in
            Text(item.message)
        }
    }
}
