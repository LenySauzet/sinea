import SwiftUI

struct ShortcutField: View {
    let model: ShortcutRecorderModel
    let settings: SettingsStore
    @Environment(\.controlActiveState) private var activeState

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.control + 1, style: .continuous)
        HStack(spacing: 6) {
            Button(action: model.start) {
                content
                    .frame(minHeight: 22, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .interactivePointer()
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
                .interactivePointer()
                .accessibilityLabel("Remove Shortcut")
            }
        }
        .padding(.leading, Space.xs)
        .padding(.trailing, 6)
        .frame(height: 26)
        .background(shape.fill(Palette.Surface.card))
        .overlay(shape.strokeBorder(Palette.Line.control, lineWidth: 0.5))
        .overlay(shape.inset(by: -3).strokeBorder(Palette.Signal.focus, lineWidth: 3).opacity(model.isRecording ? 1 : 0))
        .onDisappear { model.stop() }
        .onChange(of: activeState) { if activeState != .key { model.stop() } }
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
