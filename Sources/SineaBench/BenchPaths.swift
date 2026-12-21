import Foundation

enum BenchPaths {
    static let root = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../..").standardizedFileURL
    static let lexicon = root.appending(path: "Resources/Lexicons/fr.txt")
    static let prompts = root.appending(path: "Resources/Phrases/fr.txt")
    static let shippedFlow = root.appending(path: "Resources/Flow")
    static let corpus = URL.cachesDirectory.appending(path: "Sinea/corpora/fra_sentences.tsv")
    static let flowWork = URL.cachesDirectory.appending(path: "Sinea/flow")
    static let wordJournal = URL.applicationSupportDirectory.appending(path: "Sinea/traces.jsonl")
    static let phraseJournal =
        Environment.value("PHRASES").map { URL(filePath: $0) } ?? URL.applicationSupportDirectory.appending(path: "Sinea/phrases.jsonl")
}
