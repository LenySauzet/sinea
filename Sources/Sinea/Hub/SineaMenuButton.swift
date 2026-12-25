import SwiftUI

struct SineaMenuButton: View {
    let firstName: String?
    @Binding var isPresented: Bool
    let items: () -> [MenuItem]

    var body: some View {
        Button {
            isPresented.toggle()
        } label: {
            if let firstName, !firstName.isEmpty {
                Monogram(name: firstName, size: Metrics.Titlebar.avatar)
            } else {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: Metrics.Hub.titlebarActionGlyph))
            }
        }
        .buttonStyle(.titlebar)
        .richTooltip("Sinea", alignment: .bottomTrailing, isEnabled: !isPresented)
        .accessibilityLabel("Sinea Menu")
        .hubPopover(isPresented: $isPresented, label: "Sinea Menu") {
            HubMenu(items: items()) { isPresented = false }
        }
    }
}
