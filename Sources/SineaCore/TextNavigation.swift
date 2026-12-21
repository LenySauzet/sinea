public enum TextNavigation {
    public static func target(from offset: Int, by motion: TextMotion, forward: Bool, in text: String) -> Int {
        let characters = Array(text)
        let position = min(max(offset, 0), characters.count)
        switch motion {
        case .character:
            return min(max(position + (forward ? 1 : -1), 0), characters.count)
        case .word:
            return forward ? wordEnd(after: position, in: characters) : wordStart(before: position, in: characters)
        case .line, .paragraph:
            return forward ? paragraphEnd(from: position, in: characters) : paragraphStart(from: position, in: characters)
        case .verticalLine, .document:
            return forward ? characters.count : 0
        }
    }

    private static func isWordCharacter(_ character: Character) -> Bool {
        character.isLetter || character.isNumber
    }

    private static func wordEnd(after offset: Int, in characters: [Character]) -> Int {
        var index = offset
        while index < characters.count, !isWordCharacter(characters[index]) { index += 1 }
        while index < characters.count, isWordCharacter(characters[index]) { index += 1 }
        return index
    }

    private static func wordStart(before offset: Int, in characters: [Character]) -> Int {
        var index = offset
        while index > 0, !isWordCharacter(characters[index - 1]) { index -= 1 }
        while index > 0, isWordCharacter(characters[index - 1]) { index -= 1 }
        return index
    }

    private static func paragraphStart(from offset: Int, in characters: [Character]) -> Int {
        var index = offset
        while index > 0, characters[index - 1] != "\n" { index -= 1 }
        return index
    }

    private static func paragraphEnd(from offset: Int, in characters: [Character]) -> Int {
        var index = offset
        while index < characters.count, characters[index] != "\n" { index += 1 }
        return index
    }
}
