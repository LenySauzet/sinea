import Testing

@testable import SineaFlow

struct GestureTrieTests {
    @Test func walksGesturePathsDownToTheirWords() throws {
        let model = try CompactLanguageModel(data: LanguageFixture.data)
        let trie = GestureTrie(languageModel: model)
        let node = try #require(
            "chat".compactMap(GestureTrie.key(for:)).reduce(GestureTrie.root as GestureTrie.Node?) { node, key in
                node.flatMap { trie.child(of: $0, key: key) }
            })
        #expect(trie.words(at: node) == [model.identifier(of: "chat")])
        #expect(trie.path(to: node).map(GestureTrie.letter(for:)) == Array("chat"))
        #expect(trie.lastKey(of: node) == GestureTrie.key(for: "t"))
        #expect(trie.lastKey(of: GestureTrie.root) == nil)
        #expect(trie.bestScore(below: GestureTrie.root) == -1)
    }

    @Test func collapsesDoubledLettersIntoOneKey() throws {
        let model = try CompactLanguageModel(data: LanguageFixture.data)
        let trie = GestureTrie(languageModel: model)
        let path = "tele".compactMap(GestureTrie.key(for:))
        let node = try #require(
            path.reduce(GestureTrie.root as GestureTrie.Node?) { node, key in node.flatMap { trie.child(of: $0, key: key) } })
        #expect(trie.words(at: node) == [model.identifier(of: "telle")])
    }
}
