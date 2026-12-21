import SwiftUI

struct HubPage<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Metrics.Hub.sectionGap) {
                content
            }
            .frame(maxWidth: Metrics.Hub.contentMaxWidth, alignment: .leading)
            .padding(Metrics.Hub.contentInset)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Palette.Surface.canvas)
    }
}
