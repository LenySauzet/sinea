struct WordSequences {
    typealias ID = Int32
    typealias WordID = CompactLanguageModel.WordID

    static let empty: ID = 0

    private var parents: [ID] = [empty]
    private var lastWords: [WordID] = [CompactLanguageModel.boundary]
    private var known: [UInt64: ID] = [:]

    mutating func appending(_ word: WordID, to sequence: ID) -> ID {
        let key = packed(sequence, word)
        if let existing = known[key] { return existing }
        let appended = ID(parents.count)
        parents.append(sequence)
        lastWords.append(word)
        known[key] = appended
        return appended
    }

    func words(in sequence: ID) -> [WordID] {
        var words: [WordID] = []
        var current = sequence
        while current != Self.empty {
            words.append(lastWords[Int(current)])
            current = parents[Int(current)]
        }
        return words.reversed()
    }

    func context(of sequence: ID, after prior: [WordID], length: Int) -> [WordID] {
        var context: [WordID] = []
        context.reserveCapacity(length)
        var current = sequence
        while current != Self.empty, context.count < length {
            context.append(lastWords[Int(current)])
            current = parents[Int(current)]
        }
        context.append(contentsOf: prior.reversed().prefix(length - context.count))
        context.append(contentsOf: repeatElement(CompactLanguageModel.boundary, count: length - context.count))
        return context.reversed()
    }
}

func packed(_ high: Int32, _ low: Int32) -> UInt64 {
    UInt64(UInt32(bitPattern: high)) << 32 | UInt64(UInt32(bitPattern: low))
}
