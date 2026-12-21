import Foundation

public struct PhraseRecord: Sendable, Codable, Equatable, Identifiable {
    public let id: UUID
    public let language: Language
    public let layout: LayoutID
    public let sentence: String
    public let strokes: [TimedStroke]

    public init(id: UUID = UUID(), language: Language, layout: LayoutID, sentence: String, strokes: [TimedStroke]) {
        self.id = id
        self.language = language
        self.layout = layout
        self.sentence = sentence
        self.strokes = strokes
    }

    public static func all(in journal: String) -> [PhraseRecord] {
        let decoder = JSONDecoder()
        return journal.split(whereSeparator: \.isNewline).compactMap { try? decoder.decode(PhraseRecord.self, from: Data($0.utf8)) }
    }
}
