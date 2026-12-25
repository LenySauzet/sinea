import SwiftUI

extension View {
    func hubPopover(
        isPresented: Binding<Bool>, label: String, alignment: HorizontalAlignment = .trailing,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        modifier(HubPopoverSource(isPresented: isPresented, label: label, alignment: alignment, panel: content))
    }

    func hubPopoverHost() -> some View {
        modifier(HubPopoverHost())
    }
}
