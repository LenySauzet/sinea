import Foundation

nonisolated struct FirstSentence: Codable, Equatable {
    let traced: String
    let sent: String
    let isCleaned: Bool
    let duration: TimeInterval
    let words: Int
    let rightFirstTime: Int
    let date: Date

    var durationText: String? {
        duration >= 0.1 ? duration.formatted(.number.precision(.fractionLength(1))) + " s" : nil
    }

    var accuracyText: String {
        "\(rightFirstTime) of \(words) \(words == 1 ? "word" : "words") right first time"
    }
}
