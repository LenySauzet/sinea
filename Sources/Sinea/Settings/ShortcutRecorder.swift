import SwiftUI

struct ShortcutRecorder: View {
    @State private var model: ShortcutRecorderModel
    private let settings: SettingsStore

    init(settings: SettingsStore, hotKey: HotKey) {
        self.settings = settings
        _model = State(initialValue: ShortcutRecorderModel(settings: settings, hotKey: hotKey))
    }

    var body: some View {
        SettingsRow("Shortcut", detail: model.problem ?? "Press it in any app.", warning: model.problem != nil) {
            ShortcutField(model: model, settings: settings)
        }
    }
}
