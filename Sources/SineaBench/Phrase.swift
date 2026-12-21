import SineaCore

struct Phrase {
    let text: String
    let words: [String]

    init(text: String) {
        self.text = text
        words = LanguageModel.tokens(in: text)
    }
}
