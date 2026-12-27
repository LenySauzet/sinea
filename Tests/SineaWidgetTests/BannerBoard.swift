import SwiftUI

@testable import Sinea

struct BannerBoard: View {
    static let size = CGSize(width: 1_180, height: 920)

    let photo: Bundle
    let procedural: Bundle

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Page banners").textRole(.page)
            Grid(horizontalSpacing: 20, verticalSpacing: 18) {
                GridRow {
                    labeled("Home · loops") {
                        Banner(
                            plate: .home, headline: "One word, *a whole address.*",
                            message: "Give a short word to the text you type all day.",
                            action: Banner.Action(title: "Open Snippets") {})
                    }
                    labeled("Insights · halo") {
                        Banner(plate: .insights, headline: "40,260 words. *A short novel.*", message: "You crossed it on 26 November.")
                    }
                }
                GridRow {
                    labeled("Practice · waves") {
                        Banner(
                            plate: .practice, headline: "Trace whole *sentences.*", message: "French sentences, one stroke each.",
                            chips: ["One stroke per sentence"])
                    }
                    labeled("Dictionary · weave") {
                        Banner(
                            plate: .dictionary, headline: "Teach Sinea *your words.*", message: "Add a word once, then trace it.",
                            chips: ["Figma", "SwiftUI"])
                    }
                }
                GridRow {
                    labeled("Snippets · dune") {
                        Banner(
                            plate: .snippets, headline: "Short words, *long texts.*", message: "Give it a short word and trace that.",
                            chips: ["addr → 12 rue des Lilas"])
                    }
                    labeled("Home · bundled photo") {
                        Banner(
                            plate: .home, headline: "One word, *a whole address.*", message: "Loaded from Plates/home.jpg."
                        )
                        .environment(\.plateBundle, photo)
                    }
                }
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Palette.Surface.panel)
        .environment(\.plateBundle, procedural)
    }

    private func labeled(_ title: String, @ViewBuilder banner: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).textRole(.label).foregroundStyle(Palette.Ink.tertiary)
            banner()
        }
        .frame(width: 552)
    }
}
