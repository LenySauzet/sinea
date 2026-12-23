import SwiftUI

struct SidebarFooter: View {
    let gettingStarted: GettingStarted
    let isCollapsed: Bool
    let start: (GettingStarted.Goal) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if !gettingStarted.isDismissed {
                GettingStartedCard(gettingStarted: gettingStarted, start: start)
                    .frame(width: Metrics.Hub.sidebarRowWidth)
                    .sidebarLabel(isCollapsed)
                    .transition(reduceMotion ? .opacity : .materialize(scale: 0.96, blur: 6, anchor: .bottom))
                GettingStartedRailButton(gettingStarted: gettingStarted, start: start)
                    .sidebarLabel(!isCollapsed)
                    .transition(.opacity)
            }
        }
        .frame(width: isCollapsed ? Metrics.Hub.railRowWidth : Metrics.Hub.sidebarRowWidth, alignment: .bottomLeading)
        .animation(Motion.adaptive(Motion.checklistOut, reduceMotion: reduceMotion), value: gettingStarted.isDismissed)
        .task(id: celebrates) {
            guard celebrates else { return }
            try? await Task.sleep(for: Motion.celebrationDwell)
            guard !Task.isCancelled else { return }
            gettingStarted.dismiss()
        }
    }

    private var celebrates: Bool {
        !gettingStarted.isDismissed && gettingStarted.isComplete
    }
}
