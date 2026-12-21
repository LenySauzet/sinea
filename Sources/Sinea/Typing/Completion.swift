struct Completion: Equatable {
    let typed: String
    let word: String

    var remainder: String {
        String(word.dropFirst(typed.count))
    }
}
