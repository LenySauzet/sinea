import SwiftUI

struct SettingsPane<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.SettingsWindow.groupGap) {
            content
        }
        .padding(.horizontal, Space.xl)
        .padding(.top, 20)
        .padding(.bottom, Space.xl)
        .frame(width: Metrics.SettingsWindow.width, alignment: .topLeading)
        .background(Palette.Surface.base)
    }
}
