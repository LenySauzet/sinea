import Foundation
import FoundationModels
import SineaCore

@Generable
struct RevisedText {
    @Guide(description: "The cleaned-up text, in the same language as the original")
    var text: String
}

@MainActor
public final class Reviser {
    private var vocabulary: [String] = []
    private var preparedSession: LanguageModelSession?

    public init() {}

    public static var isAvailable: Bool {
        SystemLanguageModel.default.isAvailable
    }

    public func prepare(vocabulary: [String]) {
        guard Self.isAvailable else { return }
        self.vocabulary = vocabulary
        let session = LanguageModelSession(instructions: Self.instructions(vocabulary: vocabulary))
        session.prewarm()
        preparedSession = session
    }

    public func revise(_ text: String, within limit: Duration = .seconds(4)) async -> String? {
        await withTaskGroup(of: String?.self) { group in
            group.addTask { await self.revision(of: text) }
            group.addTask {
                try? await Task.sleep(for: limit)
                return nil
            }
            let first = await group.next() ?? nil
            group.cancelAll()
            return first
        }
    }

    private func revision(of text: String) async -> String? {
        guard Self.isAvailable else { return nil }
        let session = preparedSession ?? LanguageModelSession(instructions: Self.instructions(vocabulary: vocabulary))
        preparedSession = nil
        guard
            let response = try? await session.respond(
                to: "Text: \(text)", generating: RevisedText.self,
                options: GenerationOptions(samplingMode: .greedy))
        else { return nil }
        let suggested = response.content.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !suggested.isEmpty else { return nil }
        let revised = RevisionMerge.merge(suggested, into: text)
        return revised == text ? nil : revised
    }

    private static func instructions(vocabulary: [String]) -> String {
        var instructions = """
            You clean up text that was typed by swiping across a keyboard.
            Add punctuation and capital letters, fix accents, and remove hesitations such as "euh", "hum" or "bah" and accidentally repeated words.
            Keep every other word exactly as written, in the same order: never replace, add or drop a word, even if it looks wrong. Never translate, answer, summarize or comment.

            Example
            Text: euh tu viens ce soir on mange chez moi chez moi
            Cleaned: Tu viens ce soir ? On mange chez moi.

            Example
            Text: il est a la maison ou au bureau je sais plus
            Cleaned: Il est à la maison ou au bureau, je sais plus.
            """
        if !vocabulary.isEmpty {
            instructions += "\nKeep these words spelled exactly like this: \(vocabulary.joined(separator: ", "))."
        }
        return instructions
    }
}
