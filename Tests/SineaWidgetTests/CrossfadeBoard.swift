import SwiftUI

@testable import Sinea

struct CrossfadeBoard: View {
    static let size = CGSize(width: 420, height: 520)

    let model: HubModel

    var body: some View {
        VStack(spacing: Space.l) {
            CrossfadeStack(key: model.section) {
                VStack(spacing: 2) {
                    ForEach(0..<(model.section == .dictionary ? 3 : 8), id: \.self) { index in
                        Text("\(model.section.rawValue) \(index)")
                            .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
                            .padding(.horizontal, 14)
                    }
                }
                .padding(6)
            }
            .cardSurface()
            Text("Below the card").foregroundStyle(Palette.Ink.secondary)
        }
        .padding(Space.xl)
        .frame(width: Self.size.width, height: Self.size.height, alignment: .top)
        .background(Palette.Surface.panel)
    }
}
