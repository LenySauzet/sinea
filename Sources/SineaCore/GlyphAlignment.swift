public struct Glyph: Sendable, Equatable, Identifiable {
    public let id: Int
    public let character: Character
}

public enum GlyphAlignment {
    public static func align(_ word: String, after previous: [Glyph], nextID: inout Int) -> [Glyph] {
        let old = previous.map(\.character)
        let new = Array(word)
        var lengths = Array(repeating: Array(repeating: 0, count: new.count + 1), count: old.count + 1)
        for i in stride(from: old.count - 1, through: 0, by: -1) {
            for j in stride(from: new.count - 1, through: 0, by: -1) {
                lengths[i][j] = old[i] == new[j] ? lengths[i + 1][j + 1] + 1 : max(lengths[i + 1][j], lengths[i][j + 1])
            }
        }
        var glyphs: [Glyph] = []
        var i = 0
        var j = 0
        while j < new.count {
            if i < old.count, old[i] == new[j] {
                glyphs.append(previous[i])
                i += 1
                j += 1
            } else if i < old.count, lengths[i + 1][j] >= lengths[i][j + 1] {
                i += 1
            } else {
                glyphs.append(Glyph(id: nextID, character: new[j]))
                nextID += 1
                j += 1
            }
        }
        return glyphs
    }
}
