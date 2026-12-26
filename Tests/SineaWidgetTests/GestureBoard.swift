import SwiftUI

@testable import Sinea

struct GestureBoard: View {
    static let columns = 4
    static let cardWidth: CGFloat = 300

    static var size: CGSize {
        let rows = (cards.count + columns - 1) / columns
        return CGSize(width: 56 + CGFloat(columns) * (cardWidth + 16), height: 72 + CGFloat(rows) * (cardHeight + 48))
    }

    private static let cards: [(demo: GestureDemo, time: Double?, label: String)] = GestureDemo.allCases.flatMap { demo in
        let moments: [Double] =
            switch demo {
            case .openAnywhere: [0.68, 0.74, 0.82]
            case .openFromPill: [0.45, 0.66, 0.84, 0.9]
            case .close: [0.66, 0.72, 0.8, 2.2 + 0.4, 2.2 + 0.7, 2.2 + 0.78]
            case .trace: [0.18, 0.34, 0.6, 1.3, 2.2]
            case .sentence: [0.34, 0.6, 2.0, 3.0, 4.2]
            case .send, .sendAsTraced: [0.5, 0.75, 0.9, 1.05]
            case .moveCursor: [0.35, 0.62, 1.3, 2.05]
            case .typeKey: [0.42, 0.52]
            case .deleteWord: [0.3, 2.6 + 0.31]
            case .otherReadings: [0.47, 0.68]
            default: [0.45, 0.8, 1.6]
            }
        return [(demo, nil, "\(demo.rawValue) · rest")] + moments.map { (demo, $0, "\(demo.rawValue) · \($0) s") }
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
                                .background { StageSpotlight().background(Palette.Surface.well) }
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
