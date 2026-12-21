import SwiftUI

struct SidebarStatusCard: View {
    let status: AppMenu.Status?
    let shortcut: Shortcut?
    let openKeyboard: () -> Void
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.group, style: .continuous)
        ZStack {
            if let status {
                problem(status).transition(.opacity)
            } else {
                ready.transition(.opacity)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(shape.fill(colorScheme == .dark ? Color.white.opacity(0.035) : Color.white.opacity(0.55)))
        .overlay(shape.strokeBorder(Palette.Line.hairline, lineWidth: 0.5))
        .animation(Motion.adaptive(Motion.selection, reduceMotion: reduceMotion), value: status?.message)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Status")
    }

    private var ready: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "circle.fill")
                    .font(.system(size: 6))
                    .foregroundStyle(Palette.Signal.success)
                    .accessibilityHidden(true)
                Text("Ready")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(Palette.Ink.secondary)
                Spacer(minLength: Space.xs)
                if let shortcut {
                    KeyCombination(shortcut)
                        .fixedSize()
                        .accessibilityLabel("Shortcut: \(shortcut.spokenTitle)")
                }
            }
            Button(action: openKeyboard) {
                Label("Open Keyboard", systemImage: "keyboard")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.pill(.ghost, size: .small))
        }
    }

    private func problem(_ status: AppMenu.Status) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Image(systemName: Symbol.attention)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(Palette.Signal.warning)
                    .symbolEffect(.pulse, options: .nonRepeating, value: status.message)
                    .accessibilityHidden(true)
                Text(status.message)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(Palette.Ink.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(status.fixTitle, action: status.fix)
                .buttonStyle(.pill(.primary, size: .small))
                .frame(maxWidth: .infinity)
        }
    }
}
