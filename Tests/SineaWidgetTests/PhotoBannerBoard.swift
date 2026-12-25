import SwiftUI

@testable import Sinea

struct PhotoBannerBoard: View {
    static let size = CGSize(width: 1_660, height: 1_180)

    let photos: Bundle

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            AccentedText("Page banners, *photographed.*", role: .page)
            ForEach(Plate.allCases, id: \.self) { plate in
                VStack(alignment: .leading, spacing: 8) {
                    Text(plate.rawValue.capitalized).textRole(.label).foregroundStyle(Palette.Ink.tertiary)
                    HStack(alignment: .top, spacing: 20) {
                        banner(plate).frame(width: 1_040)
                        banner(plate).frame(width: 540)
                    }
                }
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Palette.Surface.panel)
    }

    private func banner(_ plate: Plate) -> Banner {
        switch plate {
        case .home:
            Banner(
                plate: plate, headline: Discovery.dictionary.headline, message: Discovery.dictionary.message,
                action: Banner.Action(title: Discovery.dictionary.actionTitle) {}, bundle: photos)
        case .insights:
            Banner(
                plate: plate, headline: "Your progress *starts here.*",
                message: "Write a few sentences. After about 50 traced words you’ll see how often Sinea gets them right on the first try.",
                action: Banner.Action(title: "Open Keyboard") {}, bundle: photos)
        case .practice:
            Banner(
                plate: plate, headline: "Trace whole *sentences.*",
                message:
                    "French sentences, one at a time, each in a single stroke. It builds speed, and each one you trace can help train Sinea.",
                chips: ["One stroke per sentence", "Pick up where you left off"], bundle: photos)
        case .dictionary:
            Banner(
                plate: plate, headline: "Teach Sinea *your words.*",
                message: "Add a word once, then trace it like any other. Sinea also learns the words you write often.",
                chips: ["Figma", "Kubernetes", "Montréal", "SwiftUI"], bundle: photos)
        case .snippets:
            Banner(
                plate: plate, headline: "Short words, *long texts.*",
                message: "An address, a signature, a link you paste all day: give it a short word and trace that instead.",
                chips: ["addr → 12 rue des Lilas", "sig → your signature"], bundle: photos)
        }
    }
}
