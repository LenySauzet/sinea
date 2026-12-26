import SwiftUI

@testable import Sinea

struct GestureBoard: View {
    static let columns = 4
    static let cardWidth: CGFloat = 330

    static var size: CGSize {
        let rows = (cards.count + columns - 1) / columns
        return CGSize(width: 56 + CGFloat(columns) * (cardWidth + 16), height: 72 + CGFloat(rows) * (cardHeight + 48))
    }

    private static let cards: [(demo: GestureDemo, time: Double?, label: String)] = GestureDemo.allCases.flatMap { demo in
        let played = demo == .sentence ? 3.6 : 1.2
        return [(demo, nil, "\(demo.rawValue) · rest"), (demo, played, "\(demo.rawValue) · \(played) s")]
    }

    private static var cardHeight: CGFloat {
        GestureScene.size.height * cardWidth / GestureScene.size.width
    }

    var body: some View {
        let scale = Self.cardWidth / GestureScene.size.width
        VStack(alignment: .leading, spacing: 16) {
            Text("Gesture demos, at rest and once played").textRole(.page)
            ForEach(Array(stride(from: 0, to: Self.cards.count, by: Self.columns)), id: \.self) { row in
                HStack(alignment: .top, spacing: 16) {
                    ForEach(Self.cards[row..<min(row + Self.columns, Self.cards.count)], id: \.label) { card in
                        VStack(alignment: .leading, spacing: 8) {
                            GestureScene(demo: card.demo, time: card.time)
                                .scaleEffect(scale, anchor: .topLeading)
                                .frame(width: Self.cardWidth, height: Self.cardHeight, alignment: .topLeading)
                                .background(Palette.Surface.well)
                                .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
                                .environment(\.colorScheme, .dark)
                            Text(card.label)
                                .textRole(.caption)
                                .foregroundStyle(Palette.Ink.secondary)
                        }
                        .padding(6)
                        .cardSurface()
                    }
                }
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Palette.Surface.panel)
    }
}
