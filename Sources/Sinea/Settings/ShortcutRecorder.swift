import SwiftUI

struct ShortcutRecorder: View {
    @State private var model: ShortcutRecorderModel
    private let settings: SettingsStore
    @Environment(\.controlActiveState) private var activeState

    init(settings: SettingsStore, hotKey: HotKey) {
        self.settings = settings
        _model = State(initialValue: ShortcutRecorderModel(settings: settings, hotKey: hotKey))
    }

    var body: some View {
        LabeledContent {
            field
        } label: {
            Text("Shortcut")
            if let problem = model.problem {
                Label(problem, systemImage: Symbol.attention)
                    .foregroundStyle(Palette.Signal.warning)
            }
        }
        .onDisappear { model.stop() }
        .onChange(of: activeState) { if activeState != .key { model.stop() } }
    }

    private var field: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.control + 1, style: .continuous)
        return HStack(spacing: 6) {
            Button(action: model.start) {
                content
                    .frame(minHeight: 22, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Shortcut")
            .accessibilityValue(model.isRecording ? "Type a shortcut" : settings.shortcut?.spokenTitle ?? "No shortcut")
            .accessibilityHint("Records a new shortcut. Press Escape to cancel, Delete to remove it.")
            if settings.shortcut != nil, !model.isRecording {
                Button(action: model.clear) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.Ink.tertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove Shortcut")
            }
        }
        .padding(.leading, Space.xs)
        .padding(.trailing, 6)
        .frame(height: 26)
        .background(shape.fill(Palette.Surface.card))
        .overlay(shape.strokeBorder(Palette.Line.control, lineWidth: 0.5))
        .overlay(shape.inset(by: -3).strokeBorder(Palette.Signal.focus, lineWidth: 3).opacity(model.isRecording ? 1 : 0))
    }

    @ViewBuilder
    private var content: some View {
        if model.isRecording {
            if model.heldModifiers.isEmpty {
                Text("Type a shortcut").foregroundStyle(Palette.Ink.tertiary).padding(.leading, Space.xs)
            } else {
                KeyCombination(Shortcut.glyphs(of: model.heldModifiers))
            }
        } else if let shortcut = settings.shortcut {
            KeyCombination(shortcut)
        } else {
            Text("No shortcut").foregroundStyle(Palette.Ink.tertiary).padding(.leading, Space.xs)
        }
    }
}
