import SwiftUI

struct DictionarySection: View {
    @Bindable var settings: SettingsStore
    let personal: PersonalStore
    @State private var newWord = ""

    var body: some View {
        Form {
            Section {
                ForEach(settings.customWords, id: \.self) { word in
                    HStack {
                        Text(word)
                        Spacer()
                        Button("Remove", systemImage: "minus.circle") { settings.removeCustomWord(word) }
                            .labelStyle(.iconOnly)
                            .buttonStyle(.borderless)
                    }
                }
                TextField("Add a word", text: $newWord)
                    .onSubmit {
                        settings.addCustomWord(newWord)
                        newWord = ""
                    }
            } footer: {
                Text("Names, brands, jargon: words you add can be traced like any other.")
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .scrollContentBackground(.hidden)
        .background(Palette.Surface.canvas)
    }
}
