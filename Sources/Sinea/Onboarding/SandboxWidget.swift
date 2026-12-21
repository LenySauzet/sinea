import SineaCore
import SwiftUI

struct SandboxWidget: View {
    static let scale: CGFloat = 0.8
    private static let ghostSize: CGFloat = 16

    @Bindable var sandbox: TracingSandbox

    var body: some View {
        let layout = sandbox.typing.layout
        let panel = Metrics.panelSize(layout, draftHeight: sandbox.draftHeight)
        let keyboard = Metrics.keyboardSize(layout)
        let shape = RoundedRectangle(cornerRadius: Metrics.panelRadius, style: .continuous)
        ComposerView(
            typing: sandbox.typing, draftHeight: $sandbox.draftHeight,
            maximumDraftHeight: Metrics.draftLineHeight * 2 + Metrics.draftVerticalPadding * 2, departure: sandbox.departure,
            actions: inertActions, prompt: sandbox.prompt
        )
        .frame(width: panel.width, height: panel.height)
        .overlay(alignment: .bottomLeading) {
            ghost
                .frame(width: keyboard.width, height: keyboard.height, alignment: .topLeading)
                .padding(Metrics.panelPadding)
        }
        .background(shape.fill(Palette.surface))
        .clipShape(shape)
        .overlay(shape.strokeBorder(Palette.surfaceStroke, lineWidth: 1))
        .allowsHitTesting(false)
        .scaleEffect(Self.scale, anchor: .topLeading)
        .frame(width: panel.width * Self.scale, height: panel.height * Self.scale, alignment: .topLeading)
        .overlay(alignment: .bottomLeading) {
            PointerSurface(layoutSize: layout.size, onInput: sandbox.handle)
                .frame(width: keyboard.width * Self.scale, height: keyboard.height * Self.scale)
                .padding(Metrics.panelPadding * Self.scale)
        }
        .elevation(.lifted)
        .environment(\.colorScheme, .dark)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Sinea keyboard")
    }

    @ViewBuilder
    private var ghost: some View {
        if let point = sandbox.ghost {
            Circle()
                .fill(Color.white.opacity(0.55))
                .frame(width: Self.ghostSize, height: Self.ghostSize)
                .shadow(color: .black.opacity(0.4), radius: 3)
                .position(x: CGFloat(point.x) * Metrics.keyPitch, y: CGFloat(point.y) * Metrics.keyPitch)
                .accessibilityHidden(true)
        }
    }

    private var inertActions: OverlayActions {
        OverlayActions(
            toggle: {}, pointer: { _ in }, selectSuggestion: { _ in }, select: { _ in }, placeCaret: { _ in }, exportRecordings: {},
            menu: { _ in [] }, followNotice: { _, _ in })
    }
}
