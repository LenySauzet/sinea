import SwiftUI

struct GestureCard: View {
    let gesture: HubGesture
    @State private var isHovered = false
    @State private var replay = 0
    @FocusState private var isFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            TrackpadDemo(motion: gesture.motion, isPlaying: (isHovered || isFocused) && !reduceMotion, replay: replay)
                .frame(maxWidth: .infinity)
                .frame(height: 100)
                .background(
                    UnevenRoundedRectangle(
                        topLeadingRadius: Radius.card - 3, topTrailingRadius: Radius.card - 3, style: .continuous
                    )
                    .fill(Palette.Surface.well)
                )
                .padding(3)
            VStack(alignment: .leading, spacing: Space.xs) {
                Text(gesture.title).textRole(.headline).foregroundStyle(Palette.Ink.primary)
                Text(gesture.detail)
                    .textRole(.caption)
                    .foregroundStyle(Palette.Ink.secondary)
                    .lineLimit(2, reservesSpace: true)
                    .fixedSize(horizontal: false, vertical: true)
                footer.frame(height: 20, alignment: .leading).padding(.top, 6)
            }
            .padding(.horizontal, Space.m)
            .padding(.top, Space.s)
            .padding(.bottom, Space.m)
        }
        .background(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).fill(Palette.Surface.card))
        .overlay(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).strokeBorder(Palette.Line.hairline, lineWidth: 0.5))
        .overlay {
            if isFocused {
                RoundedRectangle(cornerRadius: Radius.card + 3, style: .continuous)
                    .strokeBorder(Palette.Signal.focus, lineWidth: 3)
                    .padding(-3)
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .onHover { isHovered = $0 }
        .focusable(interactions: .activate)
        .focused($isFocused)
        .focusEffectDisabled()
        .onKeyPress(.space) {
            replay += 1
            return .handled
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(gesture.spokenDescription)
    }

    @ViewBuilder
    private var footer: some View {
        if gesture.isTurnedOff {
            Text("Turned off in Settings").textRole(.caption).foregroundStyle(Palette.Ink.tertiary)
        } else if let note = gesture.note {
            Text(note).textRole(.caption).foregroundStyle(Palette.Ink.tertiary)
        } else {
            HStack(spacing: 6) {
                ForEach(Array(gesture.keys.enumerated()), id: \.offset) { _, keys in
                    KeyCombination(keys)
                }
            }
        }
    }
}
