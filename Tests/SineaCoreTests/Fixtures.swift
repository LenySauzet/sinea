import Foundation

@testable import SineaCore

enum Fixtures {
    static let french = lexicon(.french)
    static let english = lexicon(.english)
    static let frenchDecoder = GestureDecoder(layout: .make(.azerty), lexicon: french)
    static let englishDecoder = GestureDecoder(layout: .make(.qwerty), lexicon: english)

    private static func lexicon(_ language: Language) -> Lexicon {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appendingPathComponent("../../Resources/Lexicons/\(language.rawValue).txt")
        let text = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
        return Lexicon(language: language, frequencyList: text).addingElisions()
    }
}
