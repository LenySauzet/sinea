import SwiftUI

struct SentRow: View {
    let text: SentText
    let remove: () -> Void
    @State var showsOriginal = false
    @Environment(ToastHost.self) private var toasts: ToastHost?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        RevealRow {
            HStack(alignment: .firstTextBaseline, spacing: Space.m) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(time)
                        .textRole(.caption)
                        .foregroundStyle(Palette.Ink.tertiary)
                    if text.isEdited { editedMarker }
                }
                .frame(width: Metrics.Home.timeWidth, alignment: .leading)
                VStack(alignment: .leading, spacing: Space.s) {
                    Text(text.inserted)
                        .textRole(.body)
                        .foregroundStyle(Palette.Ink.primary)
                        .lineLimit(showsOriginal ? nil : 4)
                        .truncationMode(.tail)
                        .fixedSize(horizontal: false, vertical: true)
                    if showsOriginal { original }
                }
                .frame(maxWidth: Metrics.Home.readableWidth, alignment: .leading)
            }
            .padding(.vertical, 13)
        } actions: {
            CopyButton(text.inserted, name: preview(text.inserted))
            if text.isEdited {
                Button(action: toggleOriginal) {
                    Image(systemName: showsOriginal ? "eye.slash" : "eye")
                        .contentTransition(.symbolEffect(.replace))
                }
                .buttonStyle(.icon())
                .richTooltip(showsOriginal ? "Hide Original" : "Show Original")
                .accessibilityLabel(showsOriginal ? "Hide Original" : "Show Original")
            }
            Button(action: remove) {
                Image(systemName: "trash")
            }
            .buttonStyle(.icon())
            .richTooltip("Delete")
            .accessibilityLabel("Delete")
        } values: {
            EmptyView()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text.inserted)
        .accessibilityValue(text.isEdited ? "\(time), edited" : time)
        .accessibilityAction(named: "Copy") { NSPasteboard.general.replaceContents(with: text.inserted) }
        .modifier(EditedActions(text: text, showsOriginal: showsOriginal, toggle: toggleOriginal, copyOriginal: copyOriginal))
        .accessibilityAction(named: "Delete", remove)
    }

    private var time: String {
        text.insertedAt.formatted(date: .omitted, time: .shortened)
    }

    private var editedMarker: some View {
        Button(action: toggleOriginal) {
            HStack(spacing: 3) {
                Image(systemName: "sparkles").font(.system(size: 9, weight: .medium))
                Text("Edited").font(.system(size: 10.5, weight: .medium))
            }
            .foregroundStyle(showsOriginal ? Palette.Signal.accentText : Palette.Ink.tertiary)
        }
        .buttonStyle(.plain)
        .interactivePointer()
        .richTooltip("Cleaned up before sending", alignment: .bottomLeading)
    }

    private var original: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .firstTextBaseline, spacing: Space.s) {
                Text("As traced")
                    .textRole(.overline)
                    .textCase(.uppercase)
                    .foregroundStyle(Palette.Ink.tertiary)
                Button("Copy Original", action: copyOriginal)
                    .buttonStyle(.plain)
                    .textRole(.captionStrong)
                    .foregroundStyle(Palette.Signal.accentText)
                    .interactivePointer()
            }
            Text(text.original)
                .textRole(.callout)
                .foregroundStyle(Palette.Ink.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, Space.m)
        .padding(.vertical, 2)
        .overlay(alignment: .leading) {
            Capsule().fill(Palette.Signal.accent.opacity(0.45)).frame(width: 2)
        }
        .transition(reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .top)))
    }

    private func copyOriginal() {
        NSPasteboard.general.replaceContents(with: text.original)
        toasts?.show(Toast("Copied “\(preview(text.original))”"))
    }

    private func toggleOriginal() {
        withAnimation(Motion.adaptive(Motion.reveal, reduceMotion: reduceMotion)) { showsOriginal.toggle() }
    }

    private func preview(_ text: String) -> String {
        text.count > 28 ? text.prefix(26).trimmingCharacters(in: .whitespaces) + "…" : text
    }
}

private struct EditedActions: ViewModifier {
    let text: SentText
    let showsOriginal: Bool
    let toggle: () -> Void
    let copyOriginal: () -> Void

    func body(content: Content) -> some View {
        if text.isEdited {
            content
                .accessibilityAction(named: showsOriginal ? "Hide Original" : "Show Original", toggle)
                .accessibilityAction(named: "Copy Original", copyOriginal)
        } else {
            content
        }
    }
}
