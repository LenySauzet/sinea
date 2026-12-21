import Foundation

public enum RevisionMerge {
    private static let hesitations: Set<String> = ["euh", "heu", "hum", "mmh", "bah", "ben", "hein"]
    private static let replacementCost = 2
    private static let gapCost = 1
    private static let maximumRepeatLength = 3

    public static func merge(_ revised: String, into original: String) -> String {
        let sources = original.split(whereSeparator: \.isWhitespace).map(String.init)
        let tokens = revised.split(whereSeparator: \.isWhitespace).map { Token(String($0)) }
        let words = tokens.indices.filter { !tokens[$0].core.isEmpty }
        let steps = align(sources.map(folded), words.map { folded(tokens[$0].core) })

        var output: [String] = []
        var emittedToken = 0
        func emitPunctuation(upTo end: Int) {
            while emittedToken < end {
                if tokens[emittedToken].core.isEmpty { output.append(tokens[emittedToken].text) }
                emittedToken += 1
            }
        }
        for step in steps {
            switch step {
            case .kept(let source, let word, let compatible):
                emitPunctuation(upTo: words[word])
                let token = tokens[words[word]]
                output.append(
                    compatible ? token.text : token.prefix + cased(sources[source], startingSentence: startsSentence(output)) + token.suffix
                )
                emittedToken = words[word] + 1
            case .inserted(let word):
                emitPunctuation(upTo: words[word])
                let suffix = tokens[words[word]].suffix
                if !suffix.isEmpty, let last = output.last {
                    let kept = last.prefix(through: last.lastIndex { $0.isLetter || $0.isNumber } ?? last.startIndex)
                    output[output.count - 1] = kept + suffix
                }
                emittedToken = words[word] + 1
            case .dropped(let source):
                guard !hesitations.contains(folded(sources[source])), !repeats(at: source, in: sources) else { continue }
                output.append(cased(sources[source], startingSentence: startsSentence(output)))
            }
        }
        emitPunctuation(upTo: tokens.count)
        return output.joined(separator: " ")
    }

    private static func repeats(at index: Int, in sources: [String]) -> Bool {
        let words = sources.map(folded)
        for length in 1...maximumRepeatLength {
            for offset in 0..<length {
                let start = index - offset
                guard start >= 0, start + length <= words.count else { continue }
                let block = words[start..<start + length]
                if start - length >= 0, words[start - length..<start] == block { return true }
                if start + 2 * length <= words.count, words[start + length..<start + 2 * length] == block { return true }
            }
        }
        return false
    }

    private enum Step {
        case kept(source: Int, word: Int, compatible: Bool)
        case inserted(word: Int)
        case dropped(source: Int)
    }

    private struct Token {
        let text: String
        let prefix: String
        let core: String
        let suffix: String

        init(_ text: String) {
            self.text = text
            let isCore: (Character) -> Bool = { $0.isLetter || $0.isNumber }
            guard let first = text.firstIndex(where: isCore), let last = text.lastIndex(where: isCore) else {
                prefix = ""
                core = ""
                suffix = ""
                return
            }
            prefix = String(text[..<first])
            core = String(text[first...last])
            suffix = String(text[text.index(after: last)...])
        }
    }

    private static func align(_ sources: [String], _ words: [String]) -> [Step] {
        let width = words.count + 1
        var cost = Array(repeating: 0, count: (sources.count + 1) * width)
        for i in 0...sources.count {
            for j in 0...words.count {
                if i == 0 || j == 0 {
                    cost[i * width + j] = (i + j) * gapCost
                    continue
                }
                let pairing = cost[(i - 1) * width + j - 1] + pairCost(sources[i - 1], words[j - 1])
                cost[i * width + j] = min(pairing, cost[(i - 1) * width + j] + gapCost, cost[i * width + j - 1] + gapCost)
            }
        }
        var steps: [Step] = []
        var i = sources.count
        var j = words.count
        while i > 0 || j > 0 {
            let here = cost[i * width + j]
            if i > 0, j > 0 {
                let pair = pairCost(sources[i - 1], words[j - 1])
                if here == cost[(i - 1) * width + j - 1] + pair {
                    steps.append(.kept(source: i - 1, word: j - 1, compatible: pair == 0))
                    i -= 1
                    j -= 1
                    continue
                }
            }
            if i > 0, here == cost[(i - 1) * width + j] + gapCost {
                steps.append(.dropped(source: i - 1))
                i -= 1
            } else {
                steps.append(.inserted(word: j - 1))
                j -= 1
            }
        }
        return steps.reversed()
    }

    private static func pairCost(_ source: String, _ word: String) -> Int {
        source == word ? 0 : replacementCost
    }

    private static func folded(_ word: some StringProtocol) -> String {
        String(word).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .replacingOccurrences(of: "’", with: "'")
            .filter { $0.isLetter || $0.isNumber || $0 == "'" || $0 == "-" }
    }

    private static func startsSentence(_ output: [String]) -> Bool {
        guard let last = output.last?.last else { return true }
        return ".!?…".contains(last)
    }

    private static func cased(_ word: String, startingSentence: Bool) -> String {
        guard startingSentence, let initial = word.first else { return word }
        return initial.uppercased() + word.dropFirst()
    }
}
