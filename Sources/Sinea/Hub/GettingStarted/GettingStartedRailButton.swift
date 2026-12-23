import SwiftUI

struct GettingStartedRailButton: View {
    let gettingStarted: GettingStarted
    let start: (GettingStarted.Goal) -> Void

    var body: some View {
        Button {
            if let next = gettingStarted.pending.first { start(next) }
        } label: {
            ChecklistRing(reached: gettingStarted.reached.count, fraction: gettingStarted.fraction, isComplete: gettingStarted.isComplete)
                .frame(width: Metrics.Hub.sidebarSymbolWidth)
        }
        .buttonStyle(SidebarRowStyle(isSelected: false, width: Metrics.Hub.railRowWidth))
        .richTooltip(tooltip, alignment: .trailing)
        .accessibilityLabel("Get started")
        .accessibilityValue(gettingStarted.progressTitle)
    }

    private var tooltip: String {
        guard let next = gettingStarted.pending.first else { return "You’re all set" }
        return "\(next.title) · \(gettingStarted.progressTitle)"
    }
}
