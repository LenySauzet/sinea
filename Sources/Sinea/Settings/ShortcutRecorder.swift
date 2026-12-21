import SwiftUI

struct ShortcutRecorder: View {
    @State private var model: ShortcutRecorderModel
    private let settings: SettingsStore

    init(settings: SettingsStore, hotKey: HotKey) {
        self.settings = settings
        _model = State(initialValue: ShortcutRecorderModel(settings: settings, hotKey: hotKey))
    }

    var body: some View {
        LabeledContent {
            ShortcutField(model: model, settings: settings)
        } label: {
            Text("Shortcut")
            if let problem = model.problem {
                Label(problem, systemImage: Symbol.attention)
                    .foregroundStyle(Palette.Signal.warning)
            }
        }
    }
}
