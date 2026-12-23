import SwiftUI

struct SidebarFooter: View {
    let status: AppMenu.Status?
    let gettingStarted: GettingStarted
    let isCollapsed: Bool
    let start: (GettingStarted.Goal) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            expanded
                .frame(width: Metrics.Hub.sidebarRowWidth)
                .sidebarLabel(isCollapsed)
            SidebarRailStatus(status: status, gettingStarted: gettingStarted, showsChecklist: showsChecklist, start: start)
                .sidebarLabel(!isCollapsed)
        }
        .frame(width: isCollapsed ? Metrics.Hub.railRowWidth : Metrics.Hub.sidebarRowWidth, alignment: .bottomLeading)
        .animation(Motion.adaptive(Motion.checklistOut, reduceMotion: reduceMotion), value: showsChecklist)
        .animation(Motion.adaptive(Motion.selection, reduceMotion: reduceMotion), value: status?.message)
        .task(id: celebrates) {
            guard celebrates else { return }
            try? await Task.sleep(for: Motion.celebrationDwell)
            guard !Task.isCancelled else { return }
            gettingStarted.dismiss()
        }
    }

    private var showsChecklist: Bool {
        !gettingStarted.isDismissed
    }

    private var celebrates: Bool {
        showsChecklist && gettingStarted.isComplete && status == nil
    }

    @ViewBuilder
    private var expanded: some View {
        if let status {
            SidebarAttentionCard(status: status)
                .transition(.opacity)
        } else if showsChecklist {
            GettingStartedCard(gettingStarted: gettingStarted, start: start)
                .transition(reduceMotion ? .opacity : .materialize(scale: 0.96, blur: 6, anchor: .bottom))
        }
    }
}
