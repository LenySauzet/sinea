import SwiftUI

struct HubPage<Content: View>: View {
    let width: HubPageWidth
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Metrics.Hub.blockGap) {
                content
            }
            .hubPageWidth(width)
            .padding(.top, Metrics.Hub.pagePadding.top)
            .padding(.bottom, Metrics.Hub.pagePadding.bottom)
            .rigidScrollEdges()
        }
        .scrollIndicators(.automatic)
        .scrollEdgeFade()
    }
}
