import SwiftUI

struct GesturesSection: View {
    let settings: SettingsStore
    let showWelcome: () -> Void

    var body: some View {
        HubPage {
            VStack(alignment: .leading, spacing: 0) {
                SectionHeader("Open and close")
                Card {
                    HStack {
                        Text("Swipe down with three fingers, in any app.").textRole(.body).foregroundStyle(Palette.Ink.primary)
                        Spacer()
                        KeyCombination(settings.shortcut)
                    }
                }
            }
        }
        .toolbar {
            Button("Show Welcome Again", action: showWelcome)
        }
    }
}
