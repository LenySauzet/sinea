import Foundation

struct DictionaryEntry: Equatable, Identifiable {
    let word: String
    let uses: Int
    var added: Date?

    var id: String { word }
}
