import SwiftUI

struct Card<Content: View>: View {
    var padding = Space.l
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface()
    }
}
