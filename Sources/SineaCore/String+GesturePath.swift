import Foundation

extension String {
    public var gesturePath: [Character] {
        let folded = lowercased()
            .replacingOccurrences(of: "œ", with: "oe")
            .replacingOccurrences(of: "æ", with: "ae")
            .folding(options: .diacriticInsensitive, locale: nil)
        var path: [Character] = []
        for character in folded where character.isASCII && character.isLetter && character != path.last {
            path.append(character)
        }
        return path
    }
}
