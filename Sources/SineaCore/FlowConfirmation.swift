public enum FlowConfirmation {
    public static func confirmed(_ decoded: [[String]], in sentText: String) -> [[String]?] {
        let sent = LanguageModel.tokens(in: sentText)
        var cursor = 0
        return decoded.map { words in
            guard let match = bestWindow(for: words, in: sent, from: cursor) else { return nil }
            cursor = match.upperBound
            return Array(sent[match])
        }
    }

    static func mismatch(between read: [String], and expected: [String]) -> Double {
        let target = Array(expected.joined())
        guard !target.isEmpty else { return 0 }
        return Double(Array(read.joined()).editDistance(to: target)) / Double(target.count)
    }

    private static func bestWindow(for words: [String], in sent: [String], from start: Int) -> Range<Int>? {
        guard !words.isEmpty, start < sent.count else { return nil }
        let traced = Array(words.joined())
        let tolerance = max(1, traced.count / 4)
        var best: (range: Range<Int>, distance: Int)?
        for lower in start..<sent.count {
            for length in max(1, words.count - 1)...(words.count + 1) where lower + length <= sent.count {
                let range = lower..<lower + length
                let distance = traced.editDistance(to: Array(sent[range].joined()))
                if distance <= tolerance, distance < (best?.distance ?? .max) {
                    best = (range, distance)
                }
            }
        }
        return best?.range
    }
}
