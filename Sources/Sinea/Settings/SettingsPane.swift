import SwiftUI

struct SettingsPane<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.SettingsPanel.groupGap) {
            content
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }
}
