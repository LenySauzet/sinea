import Foundation
import SineaCore

struct SnippetDraft: Equatable {
    let original: Snippet?
    var trigger: String
    var expansion: String

    init(editing original: Snippet? = nil) {
        self.original = original
        trigger = original?.trigger ?? ""
        expansion = original?.expansion ?? ""
    }

    private var trimmedTrigger: String {
        trigger.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var hasTrigger: Bool {
        !trimmedTrigger.isEmpty
    }

    var hasExpansion: Bool {
        !expansion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func problem(among snippets: [Snippet]) -> String? {
        if trimmedTrigger.contains(where: \.isWhitespace) { return "Triggers can’t contain spaces." }
        let taken = snippets.contains {
            $0 != original && $0.trigger.caseInsensitiveCompare(trimmedTrigger) == .orderedSame
        }
        return taken ? "“\(trimmedTrigger)” is already a snippet." : nil
    }

    func canSave(among snippets: [Snippet]) -> Bool {
        problem(among: snippets) == nil && hasTrigger && hasExpansion
    }

    @discardableResult
    func save(into settings: SettingsStore) -> Snippet? {
        guard canSave(among: settings.snippets) else { return nil }
        if let original { settings.removeSnippet(original) }
        settings.addSnippet(trigger: trimmedTrigger, expansion: expansion)
        return settings.snippets.first { $0.trigger == trimmedTrigger }
    }
}
