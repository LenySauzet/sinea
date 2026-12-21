import Testing

@testable import SineaCore

struct GlyphAlignmentTests {
    @Test func keepsTheLettersBothWordsShare() {
        var next = 0
        let pomme = GlyphAlignment.align("pomme", after: [], nextID: &next)
        let pommier = GlyphAlignment.align("pommier", after: pomme, nextID: &next)
        #expect(pommier.map(\.character) == Array("pommier"))
        #expect(Array(pommier.prefix(4)) == Array(pomme.prefix(4)))
        #expect(pommier[5] == pomme[4])
        #expect(Set(pommier.map(\.id)).subtracting(pomme.map(\.id)).count == 2)
    }

    @Test func givesFreshLettersNewIdentities() {
        var next = 0
        let first = GlyphAlignment.align("mange", after: [], nextID: &next)
        let second = GlyphAlignment.align("mangue", after: first, nextID: &next)
        #expect(second.filter { glyph in !first.contains(glyph) }.map(\.character) == ["u"])
    }
}
