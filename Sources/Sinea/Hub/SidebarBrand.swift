import SwiftUI

struct SidebarBrand: View {
    let isCollapsed: Bool
    let width: CGFloat

    var body: some View {
        HStack(spacing: 10) {
            BrandMark()
            Text("Sinea")
                .font(.system(size: 20, weight: .semibold))
                .tracking(-0.4)
                .foregroundStyle(Palette.Ink.primary)
                .fixedSize()
                .sidebarLabel(isCollapsed)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.leading, Metrics.Hub.sidebarRowPadding)
        .frame(width: width, alignment: .leading)
    }
}
