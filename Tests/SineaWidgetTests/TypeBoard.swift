import SwiftUI

@testable import Sinea

struct TypeBoard: View {
    static let size = CGSize(width: 900, height: 620)

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            AccentedText("Write by *swiping.*", role: .hero)
            AccentedText("Trace your *first sentence.*", role: .step)
            Text("Welcome back, Léa").textRole(.page)
            AccentedText("Every word you *add* is yours.", role: .card)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("14.5").displayRole(.figure).monospacedDigit()
                Text("K").displayRole(.unit).foregroundStyle(Palette.Ink.secondary)
                Text("Sinea").displayRole(.wordmark).padding(.leading, 24)
                Text("“sounds good to me”").displayRole(.quote).foregroundStyle(Palette.Ink.secondary).padding(.leading, 24)
            }
            Divider()
            Text("Body large · Glide from word to word without lifting.").textRole(.bodyLarge)
            Text("Body · Names, brands and jargon Sinea should recognise.").textRole(.body)
            Text("Headline · Activity").textRole(.headline)
            Text("Callout · right on the first try").textRole(.callout).foregroundStyle(Palette.Ink.secondary)
            Text("Label · Writing").textRole(.label).foregroundStyle(Palette.Ink.tertiary)
            Text("Caption · 1,240 words · 3 Dec").textRole(.caption).foregroundStyle(Palette.Ink.tertiary)
        }
        .foregroundStyle(Palette.Ink.primary)
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Palette.Surface.panel)
    }
}
