import SwiftUI

struct SetUpLaterSheet: View {
    let model: OnboardingModel

    var body: some View {
        VStack(alignment: .leading, spacing: Space.l) {
            Text("Set up typing later?")
                .textRole(.headline)
                .foregroundStyle(Palette.Ink.primary)
            Text("Without this, Sinea copies your text and you paste it with ⌘ V. You can allow it any time in Settings › Permissions.")
                .textRole(.body)
                .foregroundStyle(Palette.Ink.secondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: Space.s) {
                Spacer()
                Button("Go Back") { model.isConfirmingSetUpLater = false }
                    .buttonStyle(.secondaryCapsule)
                    .keyboardShortcut(.cancelAction)
                Button("Continue Without It") {
                    model.isConfirmingSetUpLater = false
                    model.skip()
                }
                .buttonStyle(.primaryCapsule)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(Space.xl)
        .frame(width: 380)
        .background(Palette.Surface.card)
        .environment(\.colorScheme, .dark)
    }
}
