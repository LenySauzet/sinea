import SwiftUI

@testable import Sinea

struct KitBoard: View {
    static let size = CGSize(width: 1180, height: 1500)
    static let states: [(String, Interaction?)] = [
        ("Rest", .rest), ("Hover", .hovered), ("Pressed", .pressed), ("Focused", .focused), ("Disabled", nil),
    ]

    @State private var appearance = Appearance.dark
    @State private var layout = "AZERTY"
    @State private var tab = "Your Words"

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(alignment: .firstTextBaseline) {
                AccentedText("Component *kit.*", role: .page)
                Spacer()
                Text("Rest · Hover · Pressed · Focused · Disabled").textRole(.callout).foregroundStyle(Palette.Ink.tertiary)
            }
            row("Pill · primary") {
                states {
                    Button {
                    } label: {
                        Label("Add Word", systemImage: "plus")
                    }.buttonStyle(.pill(.primary))
                }
            }
            row("Pill · ghost") { states { Button("Show Welcome Again") {}.buttonStyle(.pill(.ghost)) } }
            row("Pill · quiet") { states { Button("Try Again") {}.buttonStyle(.pill(.quiet)) } }
            row("Pill · on art") {
                states { Button("Share Card…") {}.buttonStyle(.pill(.onArt, size: .small)) }
                    .padding(10)
                    .background(ExposurePlate(mood: .dusk).clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous)))
            }
            row("Icon button · inline, copy confirmed, on art · chips") {
                states {
                    Button {
                    } label: {
                        Image(systemName: "doc.on.doc")
                    }.buttonStyle(.icon())
                }
                Button {
                } label: {
                    Image(systemName: "checkmark").fontWeight(.bold)
                }
                .buttonStyle(.icon(tint: Palette.Signal.success, wash: Palette.Signal.success.opacity(0.14)))
                Button {
                } label: {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.icon(.onArt))
                .padding(6)
                .background(ExposurePlate(mood: .ink).clipShape(Circle()))
                Spacer().frame(width: 16)
                KeyChip("return")
                KeyChip("return", isLit: true)
                KeyCombination(["⌥", "Space"])
            }
            row("Chip picker · rest / hover / focused / disabled · sliding segment") {
                ChipPicker(label: "Appearance", selection: $appearance, options: Appearance.allCases, title: \.title)
                ChipPicker(label: "Layout", selection: $layout, options: ["QWERTY", "AZERTY"], title: { $0 })
                    .environment(\.pinnedInteraction, .hovered)
                ChipPicker(label: "Layout", selection: $layout, options: ["QWERTY", "AZERTY"], title: { $0 })
                    .environment(\.pinnedInteraction, .focused)
                ChipPicker(label: "Layout", selection: $layout, options: ["QWERTY", "AZERTY"], title: { $0 }).disabled(true)
                SlidingSegment(
                    label: "Words", selection: $tab, options: ["Your Words", "Learned"], title: { $0 },
                    count: { $0 == "Learned" ? 112 : 24 })
            }
            HStack(alignment: .top, spacing: 12) {
                StatCard("94", value: 94, unit: "%", label: "right on the first try", delta: "3 pts", basis: "Based on 12,204 traced words")
                    .environment(\.pinnedInteraction, .hovered)
                StatCard("12.2", value: 12.2, unit: "K", label: "words this month")
                StatCard("31", value: 31, unit: "wpm", label: "average speed")
            }
            .padding(.bottom, 30)
            .zIndex(1)
            HStack(alignment: .top, spacing: 24) {
                VStack(spacing: 2) {
                    RevealRow {
                        word("Anthropic")
                    } actions: {
                        actions
                    } values: {
                        values(86, "3 Dec")
                    }
                    RevealRow {
                        word("Azerty")
                    } actions: {
                        actions
                    } values: {
                        values(41, "28 Nov")
                    }
                    .environment(\.pinnedInteraction, .hovered)
                    RevealRow(isSelected: true) {
                        word("MeshGradient")
                    } actions: {
                        actions
                    } values: {
                        values(9, "19 Oct")
                    }
                }
                .padding(6)
                .cardSurface()
                .frame(width: 520)
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 10) {
                        TooltipBubble(text: "Open Keyboard", keys: ["⌥", "Space"])
                        TooltipBubble(text: "Tue 3 Dec · 1,240 words · 96%")
                    }
                    ToastCapsule(toast: Toast("Added “Tahoe”", action: Toast.Action(title: "Undo") {}))
                    ToastCapsule(toast: Toast("Copied “Anthropic”"))
                    HStack(spacing: 10) {
                        Text("Card").textRole(.headline).foregroundStyle(Palette.Ink.primary).padding(14).hoverFill(.card)
                        Text("Card hover").textRole(.headline).foregroundStyle(Palette.Ink.primary).padding(14).hoverFill(.card)
                            .environment(\.pinnedInteraction, .hovered)
                        Text("Row hover").textRole(.body).foregroundStyle(Palette.Ink.primary).padding(10).hoverFill(.row)
                            .environment(\.pinnedInteraction, .hovered)
                    }
                }
            }
            Banner(
                mood: .dawn, headline: "40,260 words. *About a short novel.*",
                message: "You crossed it on 26 November, writing by hand on your trackpad.",
                action: Banner.Action(title: "Share Card…") {}, dismiss: {})
            inks
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Palette.Surface.panel)
    }

    private var inks: some View {
        HStack(spacing: 10) {
            ForEach(
                [
                    ("Base", Palette.Surface.base), ("Panel", Palette.Surface.panel), ("Card", Palette.Surface.card),
                    ("Raised", Palette.Surface.raised),
                ],
                id: \.0
            ) { name, surface in
                VStack(alignment: .leading, spacing: 4) {
                    Text(name).textRole(.label).foregroundStyle(Palette.Ink.primary)
                    Text("Secondary text").textRole(.body).foregroundStyle(Palette.Ink.secondary)
                    Text("Tertiary text, 4.6:1 or more").textRole(.caption).foregroundStyle(Palette.Ink.tertiary)
                    Text("Accent text").textRole(.caption).foregroundStyle(Palette.Signal.accentText)
                    HStack(spacing: 8) {
                        Text("Ready").foregroundStyle(Palette.Signal.success)
                        Text("Check").foregroundStyle(Palette.Signal.warning)
                        Text("Error").foregroundStyle(Palette.Signal.critical)
                    }
                    .textRole(.captionStrong)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: Radius.group, style: .continuous).fill(surface))
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.group, style: .continuous).strokeBorder(Palette.Line.hairline, lineWidth: 0.5))
            }
        }
    }

    private var actions: some View {
        Group {
            CopyButton("Azerty")
            Button("Remove") {}.buttonStyle(.pill(.ghost, size: .small))
        }
    }

    private func word(_ text: String) -> some View {
        Text(text).font(.system(size: 13, weight: .medium)).foregroundStyle(Palette.Ink.primary)
    }

    private func values(_ uses: Int, _ date: String) -> some View {
        HStack(spacing: 0) {
            Text(uses, format: .number).textRole(.callout).monospacedDigit().foregroundStyle(Palette.Ink.secondary).frame(
                width: 60, alignment: .trailing)
            Text(date).textRole(.callout).foregroundStyle(Palette.Ink.tertiary).frame(width: 96, alignment: .trailing)
        }
    }

    private func row(_ title: String, @ViewBuilder _ content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).textRole(.label).foregroundStyle(Palette.Ink.tertiary)
            HStack(spacing: 14) { content() }
        }
    }

    private func states(@ViewBuilder _ content: @escaping () -> some View) -> some View {
        HStack(spacing: 14) {
            ForEach(Self.states, id: \.0) { _, state in
                if let state {
                    content().environment(\.pinnedInteraction, state)
                } else {
                    content().disabled(true)
                }
            }
        }
    }
}
