import SwiftUI

struct SentencePrompt: View {
    let prompt: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.s) {
            Text("Now trace in the keyboard:")
                .textRole(.callout)
                .foregroundStyle(.white.opacity(0.6))
            Text("“\(prompt)”")
                .displayRole(.quote)
                .foregroundStyle(.white)
        }
        .accessibilityElement(children: .combine)
    }
}
