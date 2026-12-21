public struct Composer: Sendable {
    private static let joiners: Set<Character> = ["'", "’", "-", "(", "[", "«", "\"", "/"]
    private static let sentenceEnds: Set<Character> = [".", "!", "?", "…"]
    private static let spacedPunctuation: Set<Character> = [".", ",", "!", "?", ";", ":", "…"]
    private static let previousWordWindow = 80

    public let language: Language

    public init(language: Language) {
        self.language = language
    }

    public func wordEdit(for word: String, after text: String, shift: ShiftState, appendingSpace: Bool = false) -> (
        edit: TextEdit, casing: Casing
    ) {
        let separator = separator(after: text)
        let casing = casing(after: text + separator, shift: shift)
        return (TextEdit(inserting: separator + apply(casing, to: word) + (appendingSpace ? " " : "")), casing)
    }

    public func separator(after text: String) -> String {
        isAtWordBoundary(text) ? "" : " "
    }

    public static func casing(of word: String) -> Casing {
        let letters = word.filter(\.isLetter)
        if letters.count > 1, letters.allSatisfy(\.isUppercase) { return .upper }
        return letters.first?.isUppercase == true ? .capitalized : .lower
    }

    public func characterEdit(_ character: Character, after text: String, shift: ShiftState, predecessor: Predecessor) -> TextEdit {
        if predecessor == .insertedWordAndSpace, !character.isLetter, text.last == " " {
            let spacing = Self.spacedPunctuation.contains(character) ? " " : ""
            return TextEdit(deleting: 1, inserting: String(character) + spacing)
        }
        guard character.isLetter else { return TextEdit(inserting: String(character)) }
        let separator = predecessor == .insertedWord ? separator(after: text) : ""
        let context = text + separator
        let isUppercase = shift != .off || (isAtWordBoundary(context) && startsSentence(after: context))
        return TextEdit(inserting: separator + (isUppercase ? character.uppercased() : String(character)))
    }

    public func spaceEdit(after text: String, isSecondTap: Bool) -> TextEdit {
        let beforeSpace = text.dropLast().last
        if isSecondTap, text.last == " ", let beforeSpace, beforeSpace.isLetter || beforeSpace.isNumber {
            return TextEdit(deleting: 1, inserting: ". ")
        }
        return TextEdit(inserting: " ")
    }

    public func apply(_ casing: Casing, to word: String) -> String {
        switch casing {
        case .upper: word.uppercased()
        case .capitalized: word.prefix(1).uppercased() + word.dropFirst()
        case .lower: isAlwaysCapitalized(word) ? apply(.capitalized, to: word) : word
        }
    }

    public func previousWord(in text: String) -> String? {
        Tokenizer.words(in: String(text.suffix(Self.previousWordWindow))).last
    }

    private func casing(after text: String, shift: ShiftState) -> Casing {
        switch shift {
        case .locked: .upper
        case .once: .capitalized
        case .off: startsSentence(after: text) ? .capitalized : .lower
        }
    }

    private func startsSentence(after text: String) -> Bool {
        guard let lastVisible = text.last(where: { !$0.isWhitespace }) else { return true }
        let trailingWhitespace = text.reversed().prefix { $0.isWhitespace }
        guard !trailingWhitespace.isEmpty else { return false }
        return trailingWhitespace.contains(where: \.isNewline) || Self.sentenceEnds.contains(lastVisible)
    }

    private func isAtWordBoundary(_ text: String) -> Bool {
        guard let last = text.last else { return true }
        return last.isWhitespace || Self.joiners.contains(last)
    }

    private func isAlwaysCapitalized(_ word: String) -> Bool {
        language == .english && (word == "i" || word.hasPrefix("i'"))
    }
}
