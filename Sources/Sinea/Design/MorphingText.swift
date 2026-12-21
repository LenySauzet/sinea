import SineaCore
import SwiftUI

struct MorphingText: View {
    let text: String

    @State private var glyphs: [Glyph] = []
    @State private var nextID = 0

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(glyphs.enumerated()), id: \.element.id) { index, glyph in
                Text(String(glyph.character))
                    .transition(.materialize(scale: 0.4, blur: 3, anchor: Self.anchor(at: index, of: glyphs.count)))
            }
        }
        .onAppear { realign(to: text, animated: false) }
        .onChange(of: text) { _, new in realign(to: new, animated: true) }
    }

    private func realign(to word: String, animated: Bool) {
        var next = nextID
        let aligned = GlyphAlignment.align(word, after: glyphs, nextID: &next)
        nextID = next
        withAnimation(animated ? Motion.settle : nil) { glyphs = aligned }
    }

    private static func anchor(at index: Int, of count: Int) -> UnitPoint {
        let position = count > 1 ? Double(index) / Double(count - 1) : 0.5
        return UnitPoint(x: 1 - position, y: 0.62)
    }
}
