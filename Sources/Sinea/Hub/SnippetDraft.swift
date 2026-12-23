import Foundation
import SineaCore

struct SnippetDraft: Identifiable {
    let id = UUID()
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

    func problem(among snippets: [Snippet]) -> String? {
        if trimmedTrigger.contains(where: \.isWhitespace) { return "Triggers can’t contain spaces." }
        let taken = snippets.contains {
            $0 != original && $0.trigger.caseInsensitiveCompare(trimmedTrigger) == .orderedSame
        }
        return taken ? "“\(trimmedTrigger)” is already a snippet." : nil
    }

    func canSave(among snippets: [Snippet]) -> Bool {
        problem(among: snippets) == nil && !trimmedTrigger.isEmpty
            && !expansion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func save(into settings: SettingsStore) {
        guard canSave(among: settings.snippets) else { return }
        if let original { settings.removeSnippet(original) }
        settings.addSnippet(trigger: trimmedTrigger, expansion: expansion)
    }
}
