import SwiftUI

struct GesturesSection: View {
    let settings: SettingsStore
    let showWelcome: () -> Void

    private let columns = [GridItem(.adaptive(minimum: 180), spacing: Space.m, alignment: .top)]

    var body: some View {
        HubPage {
            ForEach(GestureGroup.all(shortcut: settings.shortcut, opensWithSwipe: settings.opensWithSwipe, showsPill: settings.showsPill)) {
                group in
                VStack(alignment: .leading, spacing: 0) {
                    SectionHeader(group.title)
                    LazyVGrid(columns: columns, alignment: .leading, spacing: Space.m) {
                        ForEach(group.gestures) { GestureCard(gesture: $0) }
                    }
                }
            }
            VStack(alignment: .leading, spacing: 0) {
                SectionHeader("Keys")
                Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: Space.xl, verticalSpacing: Space.m) {
                    ForEach(KeyReference.all) { reference in
                        GridRow {
                            HStack(spacing: 6) {
                                ForEach(Array(reference.keys.enumerated()), id: \.offset) { _, keys in KeyCombination(keys) }
                            }
                            Text(reference.effect)
                                .textRole(.callout)
                                .foregroundStyle(Palette.Ink.secondary)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem {
                Button("Show Welcome Again", action: showWelcome)
            }
        }
    }
}
