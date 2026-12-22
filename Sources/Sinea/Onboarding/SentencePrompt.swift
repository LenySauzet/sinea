import SwiftUI

struct SentencePrompt: View {
    let prompt: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.s) {
            Text("Trace anything, for example")
                .textRole(.callout)
                .foregroundStyle(.white.opacity(0.6))
            Text("“\(prompt)”")
                .displayRole(.quote)
                .foregroundStyle(.white)
        }
        .accessibilityElement(children: .combine)
    }
}
