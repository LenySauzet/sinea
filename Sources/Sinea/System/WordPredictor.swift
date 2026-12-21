import AppKit
import SineaCore

final class WordPredictor {
    private static let contextLength = 240

    private let checker = NSSpellChecker.shared

    init() {
        checker.automaticallyIdentifiesLanguages = false
    }

    func predictions(after text: String, language: Language) async -> [String] {
        checker.setLanguage(language.rawValue)
        let context = String(text.suffix(Self.contextLength))
        let caret = NSRange(location: (context as NSString).length, length: 0)
        return await withCheckedContinuation { continuation in
            checker.requestCandidates(
                forSelectedRange: caret,
                in: context,
                types: NSTextCheckingAllSystemTypes,
                options: nil,
                inSpellDocumentWithTag: 0,
                completionHandler: Self.resuming(continuation)
            )
        }
    }

    private nonisolated static func resuming(_ continuation: CheckedContinuation<[String], Never>)
        -> @Sendable (Int, [NSTextCheckingResult]) -> Void
    {
        { _, results in continuation.resume(returning: results.compactMap { word(in: $0.replacementString) }) }
    }

    private nonisolated static func word(in candidate: String?) -> String? {
        guard let word = candidate?.trimmingCharacters(in: .whitespaces), !word.isEmpty, !word.contains(where: \.isWhitespace) else {
            return nil
        }
        return word.replacingOccurrences(of: "’", with: "'")
    }
}
