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
        duration >= 0.1 ? DisplayFormat.seconds(duration) : nil
    }

    var accuracyText: String {
        "\(DisplayFormat.count(rightFirstTime)) of \(DisplayFormat.words(words)) right first time"
    }
}
