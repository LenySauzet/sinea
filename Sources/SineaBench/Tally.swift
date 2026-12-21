import SineaCore

struct Tally {
    var words = 0
    var wordErrors = 0
    var phrases = 0
    var exactPhrases = 0
    var elapsed = Duration.zero

    var wordAccuracy: Double { 1 - Double(wordErrors) / Double(max(words, 1)) }
    var phraseAccuracy: Double { Double(exactPhrases) / Double(max(phrases, 1)) }
    var millisecondsPerPhrase: Double { elapsed / .milliseconds(1) / Double(max(phrases, 1)) }

    mutating func record(expected: [String], decoded: [String], elapsed: Duration = .zero) {
        words += expected.count
        wordErrors += expected.editDistance(to: decoded)
        phrases += 1
        exactPhrases += expected == decoded ? 1 : 0
        self.elapsed += elapsed
    }
}
