import SwiftUI

extension View {
    func hubPageWidth(_ width: HubPageWidth) -> some View {
        frame(maxWidth: width == .centered ? Metrics.Hub.pageMaxWidth : .infinity, alignment: .leading)
            .padding(.horizontal, Metrics.Hub.pagePadding.leading)
            .frame(maxWidth: .infinity)
    }
}
