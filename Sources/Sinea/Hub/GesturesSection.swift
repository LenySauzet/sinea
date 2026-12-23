import SwiftUI

struct GesturesSection: View {
    let settings: SettingsStore
    let showWelcome: () -> Void
    @State private var selected = GestureDemo.openAnywhere
    @State private var replay = 0
    @State private var isFiring = false
    @FocusState private var isListFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.controlActiveState) private var activeState

    private var groups: [GestureGroup] {
        GestureGroup.all(shortcut: settings.shortcut, opensWithSwipe: settings.opensWithSwipe, showsPill: settings.showsPill)
    }

    var body: some View {
        let groups = groups
        let gestures = groups.flatMap(\.gestures)
        let shown = gestures.first { $0.id == selected } ?? gestures[0]
        VStack(alignment: .leading, spacing: Metrics.Hub.blockGap) {
            PageHeader("Gestures", subtitle: "Every swipe, tap and key. Pick one to see it.") {
                Button("Show Welcome Again", action: showWelcome).buttonStyle(.pill(.ghost))
            }
            .padding(.horizontal, Metrics.Hub.pagePadding.leading)
            .padding(.top, Metrics.Hub.pagePadding.top)
            .pageEntrance(0)
            HStack(alignment: .top, spacing: Space.l) {
                ScrollView {
                    list(groups, gestures: gestures)
                        .padding(.leading, Metrics.Hub.pagePadding.leading)
                        .padding(.bottom, Metrics.Hub.pagePadding.bottom)
                        .rigidScrollEdges()
                }
                .scrollIndicators(.never)
                .scrollEdgeFade()
                .frame(width: Metrics.Hub.gestureListWidth + Metrics.Hub.pagePadding.leading)
                .pageEntrance(1)
                ScrollView {
                    VStack(spacing: Space.m) {
                        stageCard(shown)
                        keysCard
                    }
                    .padding(.trailing, Metrics.Hub.pagePadding.trailing)
                    .padding(.bottom, Metrics.Hub.pagePadding.bottom)
                    .rigidScrollEdges()
                }
                .scrollIndicators(.automatic)
                .scrollEdgeFade()
                .frame(maxWidth: .infinity)
                .pageEntrance(2)
            }
        }
        .frame(maxWidth: Metrics.Hub.pageMaxWidth + Metrics.Hub.pagePadding.leading + Metrics.Hub.pagePadding.trailing, alignment: .leading)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func list(_ groups: [GestureGroup], gestures: [HubGesture]) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(groups) { group in
                Text(group.title)
                    .textRole(.label)
                    .foregroundStyle(Palette.Ink.tertiary)
                    .padding(.leading, 8)
                    .padding(.top, group.id == groups.first?.id ? 0 : 10)
                    .padding(.bottom, 4)
                    .accessibilityAddTraits(.isHeader)
                ForEach(group.gestures) { gesture in
                    GestureRow(gesture: gesture, isSelected: gesture.id == selected) {
                        selected = gesture.id
                        replay += 1
                    }
                }
            }
        }
        .sidebarSelectionPill()
        .sidebarHoverPill(fill: Palette.Navigation.panelHover)
        .animation(Motion.adaptive(Motion.selection, reduceMotion: reduceMotion), value: selected)
        .focusable()
        .focused($isListFocused)
        .focusEffectDisabled()
        .onMoveCommand { direction in
            guard let index = gestures.firstIndex(where: { $0.id == selected }) else { return }
            switch direction {
            case .up where index > 0: selected = gestures[index - 1].id
            case .down where index < gestures.count - 1: selected = gestures[index + 1].id
            default: return
            }
        }
        .onKeyPress(.space) {
            replay += 1
            return .handled
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Gestures")
    }

    private func stageCard(_ gesture: HubGesture) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                GestureStage(gesture: gesture.demo, isPlaying: activeState == .key)
                    .id("\(gesture.demo.rawValue)-\(replay)")
                    .transition(.opacity)
            }
            .onPreferenceChange(GesturePhaseKey.self) { phase in
                isFiring = phase.isFiring
            }
            .frame(height: Metrics.Hub.gestureStageHeight)
            .frame(maxWidth: .infinity)
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: Radius.card - 3, topTrailingRadius: Radius.card - 3, style: .continuous))
            .padding(3)
            .animation(.easeInOut(duration: 0.2), value: gesture.demo)
            VStack(alignment: .leading, spacing: Space.s) {
                HStack(alignment: .firstTextBaseline) {
                    Text(gesture.title)
                        .displayRole(.card)
                        .foregroundStyle(Palette.Ink.primary)
                    Spacer(minLength: Space.s)
                    trailing(gesture)
                }
                Text(gesture.detail)
                    .textRole(.callout)
                    .foregroundStyle(Palette.Ink.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Space.l)
            .padding(.top, Space.s)
            .padding(.bottom, Space.l)
        }
        .cardSurface()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(gesture.spokenDescription)
    }

    @ViewBuilder
    private func trailing(_ gesture: HubGesture) -> some View {
        if gesture.isTurnedOff {
            Text("Turned off in Settings").textRole(.caption).foregroundStyle(Palette.Ink.tertiary)
        } else if let note = gesture.note {
            Text(note)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(Palette.Signal.accentText)
                .padding(.horizontal, 7)
                .frame(height: 18)
                .background(Capsule(style: .continuous).fill(Palette.Signal.accentWash))
        } else {
            HStack(spacing: 6) {
                ForEach(Array(gesture.keys.enumerated()), id: \.offset) { _, keys in
                    KeyCombination(keys, isLit: isFiring)
                }
            }
        }
    }

    private var keysCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Keys")
                .textRole(.sectionTitle)
                .foregroundStyle(Palette.Ink.secondary)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                ForEach(Array(KeyReference.all.enumerated()), id: \.element.id) { index, reference in
                    HStack(spacing: Space.m) {
                        Text(reference.effect)
                            .font(.system(size: 12))
                            .foregroundStyle(Palette.Ink.primary)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: Space.s)
                        HStack(spacing: 6) {
                            ForEach(Array(reference.keys.enumerated()), id: \.offset) { _, keys in KeyCombination(keys) }
                        }
                    }
                    .padding(.vertical, 6)
                    .overlay(alignment: .top) {
                        if index > 0 { Rectangle().fill(Palette.Line.hairline).frame(height: 0.5) }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .padding(Space.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}
