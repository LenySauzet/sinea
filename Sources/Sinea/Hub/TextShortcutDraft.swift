import Foundation
import SineaCore

struct TextShortcutDraft: Identifiable {
    let id = UUID()
    let original: TextShortcut?
    var trigger: String
    var expansion: String

    init(editing original: TextShortcut? = nil) {
        self.original = original
        trigger = original?.trigger ?? ""
        expansion = original?.expansion ?? ""
    }

    private var trimmedTrigger: String {
        trigger.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func problem(among shortcuts: [TextShortcut]) -> String? {
        if trimmedTrigger.contains(where: \.isWhitespace) { return "Shortcuts can’t contain spaces." }
        let taken = shortcuts.contains {
            $0 != original && $0.trigger.caseInsensitiveCompare(trimmedTrigger) == .orderedSame
        }
        return taken ? "“\(trimmedTrigger)” is already a shortcut." : nil
    }

    func canSave(among shortcuts: [TextShortcut]) -> Bool {
        problem(among: shortcuts) == nil && !trimmedTrigger.isEmpty
            && !expansion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func save(into settings: SettingsStore) {
        guard canSave(among: settings.textShortcuts) else { return }
        if let original { settings.removeTextShortcut(original) }
        settings.addTextShortcut(trigger: trimmedTrigger, expansion: expansion)
    }
}
