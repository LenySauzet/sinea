import SwiftUI

struct WhatsNewOverlay: View {
    let isPresented: Bool
    let dismiss: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if isPresented {
                Palette.Surface.scrim
                    .contentShape(Rectangle())
                    .onTapGesture(perform: dismiss)
                    .transition(scrim)
                    .accessibilityHidden(true)
                WhatsNewView(dismiss: dismiss)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.stage, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: Radius.stage, style: .continuous)
                            .strokeBorder(Palette.Line.separator, lineWidth: 0.5)
                    )
                    .compositingGroup()
                    .elevation(.sheet)
                    .background {
                        Color.clear.hubShortcut(.escape, modifiers: [], action: dismiss)
                    }
                    .padding(.vertical, Metrics.ReleaseNotes.margin)
                    .transition(card)
                    .accessibilityAddTraits(.isModal)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .allowsHitTesting(isPresented)
    }

    private var scrim: AnyTransition {
        .asymmetric(
            insertion: .opacity.animation(reduceMotion ? Motion.reduced : Motion.modalScrimIn),
            removal: .opacity.animation(reduceMotion ? Motion.reduced : Motion.modalScrimOut))
    }

    private var card: AnyTransition {
        guard !reduceMotion else { return .opacity.animation(Motion.reduced) }
        return .asymmetric(
            insertion: .materialize(scale: Motion.modalRestingScale, blur: Motion.modalBlur).animation(Motion.modalIn),
            removal: .materialize(scale: Motion.modalLeavingScale, blur: Motion.modalBlur / 2).animation(Motion.modalOut))
    }
}
