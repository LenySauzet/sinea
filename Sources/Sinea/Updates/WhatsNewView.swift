import SwiftUI

struct WhatsNewView: View {
    var load: () async -> WhatsNew? = { await WhatsNew.load() }
    var bundle = Bundle.main
    let dismiss: () -> Void
    @State private var notes: WhatsNew?
    @State private var isLoaded = false
    @State private var isRevealed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            header
            if let notes {
                ScrollView {
                    VStack(alignment: .leading, spacing: Space.xl - Space.xxs) {
                        ForEach(Array(notes.features.enumerated()), id: \.element.id) { index, feature in
                            row(feature)
                                .opacity(isRevealed ? 1 : 0)
                                .offset(y: isRevealed || reduceMotion ? 0 : Motion.modalRowTravel)
                                .animation(reduceMotion ? Motion.reduced : Motion.modalRow(index), value: isRevealed)
                        }
                    }
                    .padding(.horizontal, Space.xxl - Space.xs)
                    .padding(.top, Space.l)
                    .padding(.bottom, Space.s)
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
            HStack {
                Spacer()
                Button("Continue", action: dismiss)
                    .buttonStyle(.pill(.primary, minWidth: 104))
                    .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, Space.xxl - Space.xs)
            .padding(.top, Space.l)
            .padding(.bottom, Space.xl)
        }
        .frame(width: Metrics.ReleaseNotes.width)
        .background(Palette.Surface.panel)
        .task {
            notes = await load()
            isLoaded = true
            isRevealed = true
        }
    }

    private var header: some View {
        PlateBackdrop(plate: .insights, ribbons: 28, bundle: bundle) { _ in
            LinearGradient(stops: Self.blend, startPoint: .top, endPoint: .bottom)
            VStack(alignment: .leading, spacing: Space.s + 2) {
                Text(notes.map { "Version \($0.version)" } ?? " ")
                    .font(.system(size: 11, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Palette.Ink.onWell)
                    .padding(.horizontal, Space.s + 1)
                    .frame(height: Metrics.ReleaseNotes.pillHeight)
                    .background(Capsule().fill(.black.opacity(0.28)))
                    .background(Capsule().fill(.ultraThinMaterial).environment(\.colorScheme, .dark))
                    .overlay(Capsule().strokeBorder(.white.opacity(0.22), lineWidth: 0.5))
                    .opacity(notes == nil ? 0 : 1)
                Text("What’s New")
                    .font(.system(size: 30, weight: .semibold))
                    .tracking(-0.7)
                    .foregroundStyle(Palette.Ink.primary)
                    .accessibilityAddTraits(.isHeader)
            }
            .padding(.horizontal, Space.xxl - Space.xs)
            .padding(.bottom, Space.xs)
        }
        .frame(height: Metrics.ReleaseNotes.plateHeight)
        .clipped()
    }

    private static let blend: [Gradient.Stop] =
        (0...10).map { step in
            let t = Double(step) / 10
            let eased = t * t * (3 - 2 * t)
            return Gradient.Stop(color: Palette.Surface.panel.opacity(eased), location: 0.3 + 0.62 * t)
        } + [Gradient.Stop(color: Palette.Surface.panel, location: 1)]

    private func row(_ feature: WhatsNew.Feature) -> some View {
        HStack(alignment: .top, spacing: Space.m + 2) {
            Image(systemName: feature.symbol)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Palette.Signal.accentText)
                .frame(width: Metrics.ReleaseNotes.symbolTile, height: Metrics.ReleaseNotes.symbolTile)
                .background(
                    RoundedRectangle(cornerRadius: Metrics.Inbox.tileRadius + 1, style: .continuous)
                        .fill(Palette.Signal.accentWash)
                )
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Space.xxs + 1) {
                Text(feature.title)
                    .textRole(.headline)
                    .foregroundStyle(Palette.Ink.primary)
                Text(feature.detail)
                    .textRole(.callout)
                    .foregroundStyle(Palette.Ink.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 1)
        }
        .accessibilityElement(children: .combine)
    }
}
