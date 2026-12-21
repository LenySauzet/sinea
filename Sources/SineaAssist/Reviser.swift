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
    private static let acceptedLengthRatio = 0.4...1.6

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

    public func revise(_ text: String, readings: [SwipedWord] = [], within limit: Duration = .seconds(4)) async -> String? {
        await withTaskGroup(of: String?.self) { group in
            group.addTask { await self.revision(of: text, readings: readings) }
            group.addTask {
                try? await Task.sleep(for: limit)
                return nil
            }
            let first = await group.next() ?? nil
            group.cancelAll()
            return first
        }
    }

    private func revision(of text: String, readings: [SwipedWord]) async -> String? {
        guard Self.isAvailable else { return nil }
        let session = preparedSession ?? LanguageModelSession(instructions: Self.instructions(vocabulary: vocabulary))
        preparedSession = nil
        guard
            let response = try? await session.respond(
                to: Self.prompt(for: text, readings: readings), generating: RevisedText.self,
                options: GenerationOptions(samplingMode: .greedy))
        else { return nil }
        let revised = response.content.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let ratio = Double(revised.count) / Double(max(text.count, 1))
        guard !revised.isEmpty, revised != text, Self.acceptedLengthRatio.contains(ratio) else { return nil }
        guard !RevisionCheck.invents(revised, from: text, readings: readings) else { return nil }
        return revised
    }

    private static func prompt(for text: String, readings: [SwipedWord]) -> String {
        guard !readings.isEmpty else { return "Text: \(text)" }
        let lines = readings.map { "\($0.word) → \($0.readings.joined(separator: ", "))" }
        return "Text: \(text)\nReadings:\n" + lines.joined(separator: "\n")
    }

    private static func instructions(vocabulary: [String]) -> String {
        var instructions = """
            You clean up text that was typed by swiping across a keyboard.
            A swiped word is often misread as another word with a similar shape on the keyboard. After the text, some words are listed with the other readings of the same swipe. A reading can also cut the same swipe into words differently, for example "correcte ment → correctement". When one of those readings makes the sentence more natural, use it instead.
            Also fix spelling, accents, agreement and conjugation, add punctuation and capital letters, and remove hesitations such as "euh", "hum" or "bah" and accidentally repeated words.
            Never drop other words.
            Never use a synonym or a word that is not among the readings, except to fix spelling, accents, agreement or conjugation. If a word looks wrong and none of its readings fits, keep it.
            Keep the author's meaning, language and register: never make the text more formal, keep "tu" as "tu" and "on" as "on". Never translate, answer, summarize, comment or add content.

            Example
            Text: euh tu viens ce soir on mange chez moi chez moi
            Readings:
            mange → marge, mangé
            Cleaned: Tu viens ce soir ? On mange chez moi.

            Example
            Text: il fait veau aujourd'hui je pense sortir
            Readings:
            veau → beau, bravo
            Cleaned: Il fait beau aujourd'hui, je pense sortir.
            """
        if !vocabulary.isEmpty {
            instructions += "\nKeep these words spelled exactly like this: \(vocabulary.joined(separator: ", "))."
        }
        return instructions
    }
}
