import SwiftUI

struct OverlayView: View {
    private enum Phase {
        case resting
        case hinting
        case open
    }

    @Bindable var overlay: OverlayModel
    let typing: TypingState
    let settings: SettingsStore
    let actions: OverlayActions

    @Environment(\.openSettings) private var openSettings
    @State private var hintWidth: CGFloat = 0

    private var phase: Phase {
        if overlay.isOpen { return .open }
        return overlay.isPillHovered || overlay.notice != nil || overlay.isRevising ? .hinting : .resting
    }

    private var size: CGSize {
        switch phase {
        case .resting: Metrics.pillRestingSize
        case .hinting: CGSize(width: hintWidth, height: Metrics.pillSlotHeight)
        case .open: Metrics.panelSize(typing.layout, draftHeight: overlay.draftHeight)
        }
    }

    private var cornerRadius: CGFloat {
        phase == .open ? Metrics.panelRadius : size.height / 2
    }

    var body: some View {
        morphingSurface
            .overlay(alignment: .top) {
                HintBar(typing: typing, settings: settings, isRevising: overlay.isRevising)
                    .animation(phase == .open ? Motion.reveal : Motion.exit) { bar in
                        bar.modifier(Materialize(progress: phase == .open ? 1 : 0, scale: 0.94, blur: 10, anchor: .bottom))
                    }
                    .alignmentGuide(.top) { $0[.bottom] + Metrics.islandGap }
                    .allowsHitTesting(false)
            }
            .frame(height: phase == .open ? nil : Metrics.pillSlotHeight)
            .padding(.bottom, phase == .open ? Metrics.screenMargin : Metrics.pillMargin)
            .animation(overlay.isOpen ? Motion.morph : Motion.settle, value: phase)
            .animation(Motion.settle, value: overlay.draftHeight)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .environment(\.colorScheme, .dark)
    }

    private var morphingSurface: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return Color.clear
            .frame(width: size.width, height: size.height)
            .overlay {
                invitation
                    .fixedSize()
                    .onGeometryChange(for: CGFloat.self, of: \.size.width) { hintWidth = $0 }
                    .modifier(Materialize(progress: phase == .hinting ? 1 : 0, scale: 0.85, blur: 8))
            }
            .overlay(alignment: .bottom) {
                if phase == .open {
                    ComposerView(
                        typing: typing, draftHeight: $overlay.draftHeight, maximumDraftHeight: overlay.draftMaximumHeight,
                        departure: overlay.departure, actions: actions
                    )
                    .frame(width: Metrics.panelSize(typing.layout, draftHeight: overlay.draftHeight).width)
                    .frame(maxHeight: .infinity)
                    .transition(
                        .asymmetric(
                            insertion: .materialize(scale: 0.97, blur: 20, anchor: .bottom).animation(Motion.reveal),
                            removal: .materialize(scale: 0.97, blur: 20, anchor: .bottom).animation(Motion.exit)
                        ))
                }
            }
            .clipShape(shape)
            .background(shape.fill(Palette.surface))
            .overlay {
                shape.strokeBorder(Color.white.opacity(phase == .resting ? 0.22 : 0.09), lineWidth: 1)
            }
            .overlay {
                RevisionBorder(cornerRadius: cornerRadius, isActive: overlay.isRevising && phase != .open)
            }
            .overlay {
                if phase != .open {
                    InteractionArea(onClick: actions.toggle, menu: menu)
                        .frame(width: Metrics.pillHoverArea.width, height: Metrics.pillSlotHeight)
                }
            }
    }

    @ViewBuilder
    private var invitation: some View {
        if overlay.isRevising {
            RevisionLabel()
        } else if let notice = overlay.notice {
            Text(notice)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(Palette.primaryText)
                .padding(.horizontal, Metrics.pillLabelInset)
        } else {
            HStack(spacing: 8) {
                Text("Write")
                    .foregroundStyle(Palette.primaryText)
                KeyGlyph(content: .text(settings.shortcut.title))
            }
            .font(.system(size: 11.5, weight: .medium))
            .padding(.leading, Metrics.pillLabelInset)
            .padding(.trailing, Metrics.pillInset)
        }
    }

    private func menu() -> [MenuAction] {
        let recent = actions.recentTexts().map { text in MenuAction(title: text.menuTitle) { actions.reinsert(text) } }
        return (recent.isEmpty ? [] : [MenuAction(title: "Insert Again", children: recent)]) + [
            MenuAction(title: "Settings…") {
                NSApp.activate()
                openSettings()
            },
            MenuAction(title: "Quit Sinea", action: actions.quit),
        ]
    }
}
