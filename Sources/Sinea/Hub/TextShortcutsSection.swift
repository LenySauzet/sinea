import SineaCore
import SwiftUI

struct TextShortcutsSection: View {
    @Bindable var settings: SettingsStore
    @State private var newTrigger = ""
    @State private var newExpansion = ""

    var body: some View {
        Form {
            Section {
                ForEach(settings.textShortcuts) { shortcut in
                    HStack {
                        KeyChip(shortcut.trigger, role: .literal)
                        Text(shortcut.expansion)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        Spacer()
                        Button("Remove", systemImage: "minus.circle") { settings.removeTextShortcut(shortcut) }
                            .labelStyle(.iconOnly)
                            .buttonStyle(.borderless)
                    }
                }
                HStack {
                    TextField("Shortcut", text: $newTrigger)
                        .frame(width: 110)
                    TextField("Replace with", text: $newExpansion)
                        .onSubmit(addShortcut)
                }
                .labelsHidden()
            } footer: {
                Text("Trace or type the shortcut, and Sinea replaces it when you send.")
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .scrollContentBackground(.hidden)
        .background(Palette.Surface.canvas)
    }

    private func addShortcut() {
        settings.addTextShortcut(trigger: newTrigger, expansion: newExpansion)
        newTrigger = ""
        newExpansion = ""
    }
}
