import NaturalLanguage
import SineaCore

enum LanguageDetector {
    private static let minimumWords = 3
    private static let minimumConfidence = 0.75
    private static let window = 160

    static func language(of text: String, preferring preferred: Language) -> Language {
        let recent = String(text.suffix(window))
        guard Tokenizer.words(in: recent).count >= minimumWords else { return preferred }
        let recognizer = NLLanguageRecognizer()
        recognizer.languageConstraints = Language.allCases.map(\.naturalLanguage)
        recognizer.processString(recent)
        guard let (best, confidence) = recognizer.languageHypotheses(withMaximum: 1).first, confidence >= minimumConfidence else {
            return preferred
        }
        return Language.allCases.first { $0.naturalLanguage == best } ?? preferred
    }
}

private extension Language {
    var naturalLanguage: NLLanguage {
        switch self {
        case .french: .french
        case .english: .english
        }
    }
}
