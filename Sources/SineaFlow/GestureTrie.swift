import SineaCore

public struct GestureTrie: Sendable {
    typealias Node = Int32
    static let root: Node = 0
    private static let surfaceLimit = 4
    private static let firstLetter = UInt8(ascii: "a")
    private static let lastLetter = UInt8(ascii: "z")

    private var childStart: [Int32] = []
    private var childCount: [UInt8] = []
    private var childKeys: [UInt8] = []
    private var childNodes: [Node] = []
    private let parents: [Node]
    private let keys: [UInt8]
    private let best: [Float]
    private let surfaces: [[CompactLanguageModel.WordID]]

    public init(languageModel: CompactLanguageModel) {
        var children: [[UInt8: Node]] = [[:]]
        var parents: [Node] = [Self.root]
        var keys: [UInt8] = [0]
        var best: [Float] = [-.infinity]
        var words: [[(score: Float, word: CompactLanguageModel.WordID)]] = [[]]
        for (index, word) in languageModel.words.enumerated() {
            let path = word.gesturePath.compactMap(Self.key(for:))
            guard !path.isEmpty else { continue }
            let identifier = CompactLanguageModel.WordID(index) + CompactLanguageModel.firstWord
            let score = languageModel.unigram(identifier)
            var node = Self.root
            best[Int(node)] = max(best[Int(node)], score)
            for key in path {
                if let next = children[Int(node)][key] {
                    node = next
                } else {
                    let next = Node(children.count)
                    children[Int(node)][key] = next
                    children.append([:])
                    parents.append(node)
                    keys.append(key)
                    best.append(-.infinity)
                    words.append([])
                    node = next
                }
                best[Int(node)] = max(best[Int(node)], score)
            }
            words[Int(node)].append((score, identifier))
        }
        for table in children {
            childStart.append(Int32(childKeys.count))
            childCount.append(UInt8(table.count))
            for (key, node) in table.sorted(by: { $0.key < $1.key }) {
                childKeys.append(key)
                childNodes.append(node)
            }
        }
        self.parents = parents
        self.keys = keys
        self.best = best
        surfaces = words.map { list in list.sorted { $0.score > $1.score }.prefix(Self.surfaceLimit).map(\.word) }
    }

    static func key(for letter: Character) -> UInt8? {
        guard let ascii = letter.asciiValue, (firstLetter...lastLetter).contains(ascii) else { return nil }
        return ascii - firstLetter
    }

    static func letter(for key: UInt8) -> Character {
        Character(UnicodeScalar(firstLetter + key))
    }

    func child(of node: Node, key: UInt8) -> Node? {
        let start = Int(childStart[Int(node)])
        for index in start..<start + Int(childCount[Int(node)]) where childKeys[index] == key {
            return childNodes[index]
        }
        return nil
    }

    func lastKey(of node: Node) -> UInt8? {
        node == Self.root ? nil : keys[Int(node)]
    }

    func path(to node: Node) -> [UInt8] {
        var path: [UInt8] = []
        var current = node
        while current != Self.root {
            path.append(keys[Int(current)])
            current = parents[Int(current)]
        }
        return path.reversed()
    }

    func words(at node: Node) -> [CompactLanguageModel.WordID] {
        surfaces[Int(node)]
    }

    func bestScore(below node: Node) -> Float {
        best[Int(node)]
    }
}
