import SwiftUI

struct SidebarRailStatus: View {
    let status: AppMenu.Status?
    let gettingStarted: GettingStarted
    let showsChecklist: Bool
    let start: (GettingStarted.Goal) -> Void

    var body: some View {
        if let status {
            Button(action: status.fix) {
                Image(systemName: Symbol.attention)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Palette.Signal.warning)
                    .symbolEffect(.pulse, options: .nonRepeating, value: status.message)
                    .frame(width: 28, height: 28)
                    .background(
                        RoundedRectangle(cornerRadius: Radius.control, style: .continuous).fill(Palette.Signal.warning.opacity(0.14))
                    )
                    .frame(width: Metrics.Hub.sidebarSymbolWidth)
            }
            .buttonStyle(SidebarRowStyle(isSelected: false, width: Metrics.Hub.railRowWidth))
            .richTooltip("\(status.message) · \(status.fixTitle)", alignment: .trailing)
            .accessibilityLabel(status.fixTitle)
            .accessibilityValue(status.message)
        } else if showsChecklist {
            Button {
                if let next = gettingStarted.pending.first { start(next) }
            } label: {
                ChecklistRing(
                    reached: gettingStarted.reached.count, fraction: gettingStarted.fraction, isComplete: gettingStarted.isComplete
                )
                .frame(width: Metrics.Hub.sidebarSymbolWidth)
            }
            .buttonStyle(SidebarRowStyle(isSelected: false, width: Metrics.Hub.railRowWidth))
            .richTooltip(tooltip, alignment: .trailing)
            .accessibilityLabel("Get started")
            .accessibilityValue(gettingStarted.progressTitle)
        }
    }

    private var tooltip: String {
        guard let next = gettingStarted.pending.first else { return "You’re all set" }
        return "\(next.title) · \(gettingStarted.progressTitle)"
    }
}
