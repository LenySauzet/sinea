import SwiftUI

struct ToastLayer: View {
    let host: ToastHost
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if let toast = host.current {
                ToastCapsule(toast: toast, perform: host.perform)
                    .id(toast.id)
                    .onHover(perform: host.hold)
                    .transition(transition)
                    .onAppear { AccessibilityNotification.Announcement(toast.message).post() }
            }
        }
        .padding(.bottom, 22)
    }

    private var transition: AnyTransition {
        guard !reduceMotion else { return .opacity.animation(Motion.reduced) }
        return .asymmetric(
            insertion: .modifier(active: ToastMotion(progress: 0, rise: 8), identity: ToastMotion(progress: 1, rise: 8))
                .animation(Motion.toastIn),
            removal: .modifier(active: ToastMotion(progress: 0, rise: 4), identity: ToastMotion(progress: 1, rise: 4)).animation(
                Motion.toastOut)
        )
    }
}
