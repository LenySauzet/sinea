import Foundation
import Observation
import SineaCore

@Observable
final class SettingsStore {
    private enum Key {
        static let language = "language"
        static let layout = "layout"
        static let shortcut = "shortcut"
        static let customWords = "customWords"
        static let customWordDates = "customWordDates"
        static let showsPill = "showsPill"
        static let showsMenuBarItem = "showsMenuBarItem"
        static let opensWithSwipe = "opensWithSwipe"
        static let revisesText = "revisesText"
        static let playsHaptics = "playsHaptics"
        static let textShortcuts = "textShortcuts"
        static let detectsLanguage = "detectsLanguage"
        static let learnsFromWriting = "recordsTraces"
        static let tracesPhrases = "tracesPhrases"
        static let learnsWords = "learnsWords"
        static let appearance = "appearance"
    }

    var language: Language {
        didSet { defaults.set(language.rawValue, forKey: Key.language) }
    }

    var layout: LayoutID {
        didSet { defaults.set(layout.rawValue, forKey: Key.layout) }
    }

    var shortcut: Shortcut? {
        didSet { defaults.set(shortcut.flatMap { try? JSONEncoder().encode($0) } ?? Data(), forKey: Key.shortcut) }
    }

    var customWords: [String] {
        didSet { defaults.set(customWords, forKey: Key.customWords) }
    }

    private(set) var customWordDates: [String: Date] {
        didSet { defaults.set(customWordDates, forKey: Key.customWordDates) }
    }

    var showsPill: Bool {
        didSet { defaults.set(showsPill, forKey: Key.showsPill) }
    }

    var showsMenuBarItem: Bool {
        didSet { defaults.set(showsMenuBarItem, forKey: Key.showsMenuBarItem) }
    }

    var opensWithSwipe: Bool {
        didSet { defaults.set(opensWithSwipe, forKey: Key.opensWithSwipe) }
    }

    var revisesText: Bool {
        didSet { defaults.set(revisesText, forKey: Key.revisesText) }
    }

    var playsHaptics: Bool {
        didSet { defaults.set(playsHaptics, forKey: Key.playsHaptics) }
    }

    var detectsLanguage: Bool {
        didSet { defaults.set(detectsLanguage, forKey: Key.detectsLanguage) }
    }

    var learnsFromWriting: Bool {
        didSet { defaults.set(learnsFromWriting, forKey: Key.learnsFromWriting) }
    }

    var learnsWords: Bool {
        didSet { defaults.set(learnsWords, forKey: Key.learnsWords) }
    }

    var tracesPhrases: Bool {
        didSet { defaults.set(tracesPhrases, forKey: Key.tracesPhrases) }
    }

    var appearance: Appearance {
        didSet { defaults.set(appearance.rawValue, forKey: Key.appearance) }
    }

    var textShortcuts: [TextShortcut] {
        didSet { defaults.set(try? JSONEncoder().encode(textShortcuts), forKey: Key.textShortcuts) }
    }

    var vocabulary: [String] {
        customWords + textShortcuts.map(\.trigger).filter { $0.allSatisfy(\.isLetter) }
    }

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        language = defaults.string(forKey: Key.language).flatMap(Language.init(rawValue:)) ?? .french
        layout = defaults.string(forKey: Key.layout).flatMap(LayoutID.init(rawValue:)) ?? .azerty
        shortcut = Self.shortcut(from: defaults.object(forKey: Key.shortcut))
        customWords = defaults.stringArray(forKey: Key.customWords) ?? []
        customWordDates = defaults.dictionary(forKey: Key.customWordDates) as? [String: Date] ?? [:]
        showsPill = defaults.object(forKey: Key.showsPill) as? Bool ?? true
        showsMenuBarItem = defaults.object(forKey: Key.showsMenuBarItem) as? Bool ?? true
        opensWithSwipe = defaults.object(forKey: Key.opensWithSwipe) as? Bool ?? true
        revisesText = defaults.object(forKey: Key.revisesText) as? Bool ?? true
        playsHaptics = defaults.object(forKey: Key.playsHaptics) as? Bool ?? true
        detectsLanguage = defaults.object(forKey: Key.detectsLanguage) as? Bool ?? true
        learnsFromWriting = defaults.object(forKey: Key.learnsFromWriting) as? Bool ?? true
        tracesPhrases = defaults.object(forKey: Key.tracesPhrases) as? Bool ?? true
        learnsWords = defaults.object(forKey: Key.learnsWords) as? Bool ?? true
        appearance = defaults.string(forKey: Key.appearance).flatMap(Appearance.init(rawValue:)) ?? .dark
        textShortcuts = defaults.data(forKey: Key.textShortcuts).flatMap { try? JSONDecoder().decode([TextShortcut].self, from: $0) } ?? []
    }

    private static func shortcut(from stored: Any?) -> Shortcut? {
        switch stored {
        case let data as Data: try? JSONDecoder().decode(Shortcut.self, from: data)
        case let name as String: Shortcut(legacy: name) ?? .optionSpace
        default: .optionSpace
        }
    }

    func addCustomWord(_ word: String, at date: Date = .now) {
        let trimmed = word.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !customWords.contains(trimmed) else { return }
        customWords.append(trimmed)
        customWords.sort { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
        customWordDates[trimmed] = date
    }

    func removeCustomWord(_ word: String) {
        customWords.removeAll { $0 == word }
        customWordDates[word] = nil
    }

    func addTextShortcut(trigger: String, expansion: String) {
        let trigger = trigger.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trigger.isEmpty, !trigger.contains(where: \.isWhitespace), !expansion.isEmpty else { return }
        textShortcuts.removeAll { $0.trigger.caseInsensitiveCompare(trigger) == .orderedSame }
        textShortcuts.append(TextShortcut(trigger: trigger, expansion: expansion))
        textShortcuts.sort { $0.trigger.localizedCaseInsensitiveCompare($1.trigger) == .orderedAscending }
    }

    func removeTextShortcut(_ shortcut: TextShortcut) {
        textShortcuts.removeAll { $0 == shortcut }
    }
}

extension Language {
    var title: String {
        switch self {
        case .french: "French"
        case .english: "English"
        }
    }

    var nativeTitle: String {
        switch self {
        case .french: "Français"
        case .english: "English"
        }
    }
}

extension LayoutID {
    var title: String { rawValue.uppercased() }
}
