import SineaCore
import SwiftUI

struct SandboxWidget: View {
    static let scale: CGFloat = 0.8

    @Bindable var sandbox: TracingSandbox

    var body: some View {
        let layout = sandbox.typing.layout
        let panel = Metrics.panelSize(layout, draftHeight: sandbox.draftHeight)
        let keyboard = Metrics.keyboardSize(layout)
        let shape = RoundedRectangle(cornerRadius: Metrics.panelRadius, style: .continuous)
        ComposerView(
            typing: sandbox.typing, draftHeight: $sandbox.draftHeight,
            maximumDraftHeight: Metrics.draftLineHeight * 2 + Metrics.draftVerticalPadding * 2, departure: nil,
            actions: inertActions, prompt: ""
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
        .elevation(.lifted)
        .environment(\.colorScheme, .dark)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Example of tracing a word")
    }

    private var ghost: some View {
        GhostFinger(position: sandbox.ghost.map { CGPoint(x: CGFloat($0.x) * Metrics.keyPitch, y: CGFloat($0.y) * Metrics.keyPitch) })
    }

    private var inertActions: OverlayActions {
        OverlayActions(
            toggle: {}, pointer: { _ in }, selectSuggestion: { _ in }, select: { _ in }, placeCaret: { _ in }, exportRecordings: {},
            menu: { _ in [] }, followNotice: { _, _ in })
    }
}
