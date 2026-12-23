import SwiftUI

struct WhatsNewView: View {
    var load: () async -> WhatsNew? = { await WhatsNew.load() }
    let dismiss: () -> Void
    @State private var notes: WhatsNew?
    @State private var isLoaded = false

    var body: some View {
        VStack(spacing: 0) {
            header
            if let notes {
                ScrollView {
                    VStack(alignment: .leading, spacing: Space.l + 2) {
                        ForEach(Array(notes.features.enumerated()), id: \.element.id) { index, feature in
                            row(feature, index: index)
                        }
                    }
                    .padding(Space.xl)
                    .rigidScrollEdges()
                }
                .scrollEdgeFade()
                .frame(maxHeight: Metrics.ReleaseNotes.listHeight)
            } else if isLoaded {
                Text("Release notes aren’t available in this build.")
                    .textRole(.body)
                    .foregroundStyle(Palette.Ink.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(Space.xxl)
            }
            Rectangle().fill(Palette.Line.hairline).frame(height: 0.5)
            HStack {
                Spacer()
                Button("Continue", action: dismiss)
                    .buttonStyle(.pill(.primary, minWidth: 96))
                    .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, Space.xl)
            .padding(.vertical, Space.l)
        }
        .frame(width: Metrics.ReleaseNotes.width)
        .background(Palette.Surface.panel)
        .task {
            notes = await load()
            isLoaded = true
        }
    }

    private var header: some View {
        ZStack(alignment: .bottomLeading) {
            ExposurePlate(mood: .dawn, ribbons: 28)
            LinearGradient(colors: [.clear, .black.opacity(0.35)], startPoint: .top, endPoint: .bottom)
            VStack(alignment: .leading, spacing: Space.xs) {
                Text(notes.map { "VERSION \($0.version)" } ?? " ")
                    .textRole(.overline)
                    .foregroundStyle(Palette.Ink.onWellSecondary)
                AccentedText("What’s *new* in Sinea", role: .card, color: Palette.Ink.onWell)
            }
            .padding(Space.xl)
        }
        .frame(height: Metrics.ReleaseNotes.plateHeight)
        .clipped()
    }

    private func row(_ feature: WhatsNew.Feature, index: Int) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.m + 2) {
            Text(String(format: "%02d", index + 1))
                .font(.displayItalic(20))
                .foregroundStyle(Palette.Signal.accentText)
                .frame(width: 24, alignment: .leading)
            VStack(alignment: .leading, spacing: Space.xs) {
                Text(feature.title)
                    .textRole(.headline)
                    .foregroundStyle(Palette.Ink.primary)
                Text(feature.detail)
                    .textRole(.callout)
                    .foregroundStyle(Palette.Ink.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
