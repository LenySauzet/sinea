import Foundation

struct WordDraft: Equatable {
    let original: String?
    var word: String

    init(editing original: String? = nil) {
        self.original = original
        word = original ?? ""
    }

    var trimmed: String {
        word.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isBlank: Bool {
        trimmed.isEmpty
    }

    func problem(among words: [String]) -> String? {
        let taken = words.contains { $0 != original && $0.caseInsensitiveCompare(trimmed) == .orderedSame }
        return taken ? "Already in your dictionary" : nil
    }

    func canSave(among words: [String]) -> Bool {
        problem(among: words) == nil && !isBlank
    }

    @discardableResult
    func save(into settings: SettingsStore) -> String? {
        guard canSave(among: settings.customWords) else { return nil }
        guard let original else {
            settings.addCustomWord(trimmed)
            return trimmed
        }
        guard original != trimmed else { return trimmed }
        let date = settings.customWordDates[original] ?? .now
        settings.removeCustomWord(original)
        settings.addCustomWord(trimmed, at: date)
        return trimmed
    }
}
