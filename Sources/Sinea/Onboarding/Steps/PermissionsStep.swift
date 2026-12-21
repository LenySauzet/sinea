import SwiftUI

struct PermissionsStep: View {
    let model: OnboardingModel
    let permissions: PermissionCenter

    var body: some View {
        PermissionCard(
            capability: .pasting, symbol: "keyboard.badge.ellipsis",
            purpose:
                "Sinea pastes what you send into the app you’re using. It also reads the selected text when you open it, and keeps the pointer still while you move the cursor.",
            permissions: permissions
        )
        .onChange(of: permissions.status(of: .pasting).isGranted, initial: true) { _, granted in
            model.isContinueBlocked = !granted
        }
    }
}
