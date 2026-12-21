public struct SentenceAdvisor: Sendable {
    private static let sentenceBoundaries: Set<Character> = [".", "!", "?", "\n", "…"]
    private static let frenchInterrogatives: Set<String> = [
        "pourquoi", "comment", "quand", "où", "combien", "quel", "quelle", "quels", "quelles", "qui", "quoi", "lequel", "laquelle",
        "lesquels", "lesquelles",
    ]
    private static let englishInterrogatives: Set<String> = [
        "why", "how", "when", "where", "what", "which", "who", "whom", "whose", "do", "does", "did", "is", "are", "was", "were", "can",
        "could", "would", "should", "will", "shall", "may", "have", "has",
    ]
    private static let frenchInvertedSubjects: Set<String> = ["tu", "vous", "t"]

    public let language: Language

    public init(language: Language) {
        self.language = language
    }

    public func expectsQuestionMark(after text: String) -> Bool {
        let words = Tokenizer.words(in: String(currentSentence(in: text)).replacing("-", with: " "))
        guard words.count >= 2 else { return false }
        switch language {
        case .french:
            return Self.frenchInterrogatives.contains(words[0])
                || Self.frenchInvertedSubjects.contains(words[1])
                || zip(words, words.dropFirst()).contains { $0 == "est" && $1 == "ce" }
        case .english:
            return Self.englishInterrogatives.contains(words[0])
        }
    }

    private func currentSentence(in text: String) -> Substring {
        guard let boundary = text.lastIndex(where: Self.sentenceBoundaries.contains) else { return text[...] }
        return text[text.index(after: boundary)...]
    }
}
