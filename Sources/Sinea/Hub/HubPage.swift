import SwiftUI

struct HubPage<Content: View>: View {
    var maxWidth = Metrics.Hub.pageMaxWidth
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Metrics.Hub.blockGap) {
                content
            }
            .frame(maxWidth: maxWidth, alignment: .leading)
            .padding(Metrics.Hub.pagePadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .rigidScrollEdges()
        }
        .scrollIndicators(.automatic)
        .scrollEdgeFade()
    }
}
