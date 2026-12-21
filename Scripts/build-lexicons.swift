import Foundation

struct Source {
    let language: String
    let url: URL
    let limit: Int
    let pattern: String
    let singleLetterWords: Set<String>
    let restoredWords: [String]
}

let base = "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018"
let frenchLetters = "a-zàâäçéèêëîïôöùûüÿœæ"

let sources = [
    Source(
        language: "fr",
        url: URL(string: "\(base)/fr/fr_50k.txt")!,
        limit: 40_000,
        pattern: "^[\(frenchLetters)]+('|'[\(frenchLetters)]+)?$",
        singleLetterWords: ["a", "à", "y"],
        restoredWords: []
    ),
    Source(
        language: "en",
        url: URL(string: "\(base)/en/en_50k.txt")!,
        limit: 30_000,
        pattern: "^[a-z]+$",
        singleLetterWords: ["a", "i"],
        restoredWords: """
        i'm don't it's that's can't i'll you're didn't what's i've let's he's there's doesn't won't isn't we're \
        they're she's wasn't couldn't wouldn't you'll haven't aren't i'd we'll you've shouldn't who's we've \
        they'll he'll you'd ain't hasn't weren't
        """.split(separator: " ").map(String.init)
    ),
]

func entries(for source: Source) throws -> [(word: String, count: Int)] {
    let text = try String(contentsOf: source.url, encoding: .utf8)
    let regex = try Regex(source.pattern)
    var seen = Set<String>()
    var result: [(word: String, count: Int)] = []
    for line in text.split(separator: "\n") {
        let parts = line.split(separator: " ")
        guard parts.count == 2, let count = Int(parts[1]) else { continue }
        let word = String(parts[0])
        guard word.wholeMatch(of: regex) != nil, !seen.contains(word) else { continue }
        guard word.count > 1 || source.singleLetterWords.contains(word) else { continue }
        seen.insert(word)
        result.append((word, count))
        if result.count == source.limit { break }
    }
    for (offset, word) in source.restoredWords.enumerated() where !seen.contains(word) {
        let rank = min(result.count - 1, 40 + offset * 6)
        result.insert((word, result[rank].count), at: rank)
    }
    return result
}

let output = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? "Resources/Lexicons")
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
for source in sources {
    let lines = try entries(for: source).map { "\($0.word) \($0.count)" }
    let file = output.appendingPathComponent("\(source.language).txt")
    try (lines.joined(separator: "\n") + "\n").write(to: file, atomically: true, encoding: .utf8)
    print("\(source.language): \(lines.count) words → \(file.path)")
}
