import Foundation
import SineaCore
import SineaFlow

struct LiveTally {
    static let pointsPerUpdate = 12
    private static let pointsPerLengthBucket = 200
    private static let lengthBuckets = 4
    private static let tickRanks = 2...12

    var updates = 0
    var time = Duration.zero
    private var timeByLength: [Int: (time: Duration, count: Int)] = [:]
    private var replacedWords = 0
    private var unsettledWords = 0
    private var changedAtLift = 0
    private var tentativeWords = 0
    private var pendingLetters = 0
    private var settledAtLift = 0
    private var ticksInFirstHalf = 0
    private var ticksInSecondHalf = 0
    private var ticksByRank: [Int: Int] = [:]
    private var wordsByRank: [Int: Int] = [:]
    private var shownMatchesFinal = 0
    private var rawMatchesFinal = 0
    private var rawRight = 0
    private var phrases = 0

    mutating func replay(
        _ points: [Point], expected: [String], final: FlowReading, with recognizer: FlowRecognizer, transcript: LiveTranscript,
        showsFailures: Bool
    ) throws {
        var transcript = transcript
        var heard = 0
        var lastRaw: [String] = []
        var shown: [String] = []
        var settled: [String] = []
        for end in stride(from: Self.pointsPerUpdate, through: points.count, by: Self.pointsPerUpdate) {
            var live = FlowReading.empty
            let spent = try ContinuousClock().measure {
                live = try recognizer.read([Array(points.prefix(end))], before: [], finishing: false)
            }
            time += spent
            let bucket = min(end / Self.pointsPerLengthBucket, Self.lengthBuckets)
            timeByLength[bucket, default: (.zero, 0)].time += spent
            timeByLength[bucket, default: (.zero, 0)].count += 1
            updates += 1
            transcript.update(with: live)
            lastRaw = live.best
            replacedWords += Self.differences(shown, transcript.words)
            unsettledWords += Self.differences(settled, transcript.settled) + max(settled.count - transcript.settled.count, 0)
            shown = transcript.words
            settled = transcript.settled
            tentativeWords += transcript.tentative.count
            if transcript.words.count > max(heard, 1) {
                if end * 2 > points.count { ticksInSecondHalf += 1 } else { ticksInFirstHalf += 1 }
                ticksByRank[min(transcript.words.count, Self.tickRanks.upperBound), default: 0] += 1
            }
            heard = max(heard, transcript.words.count)
            pendingLetters += transcript.pending.count
        }
        phrases += 1
        settledAtLift += settled.count
        changedAtLift += Self.differences(shown, final.best)
        let head = Array(final.best.dropLast())
        shownMatchesFinal += shown.starts(with: head) ? 1 : 0
        rawMatchesFinal += lastRaw.starts(with: head) ? 1 : 0
        rawRight += lastRaw.starts(with: expected.dropLast()) ? 1 : 0
        for rank in Self.tickRanks.lowerBound...max(expected.count, Self.tickRanks.lowerBound) where rank <= expected.count {
            wordsByRank[min(rank, Self.tickRanks.upperBound), default: 0] += 1
        }
        if showsFailures, !shown.starts(with: head) {
            print(
                "      affiché « \(shown.joined(separator: " ")) » brut « \(lastRaw.joined(separator: " ")) » final « \(final.best.joined(separator: " ")) »"
            )
        }
    }

    func report(words: Int) {
        let count = Double(max(phrases, 1))
        print(
            String(
                format:
                    "  en direct : %.1f mises à jour par phrase, %.2f mots remplacés à l'écran par phrase, %.2f mots posés retirés, %.2f mots changés à la levée",
                Double(updates) / count, Double(replacedWords) / count, Double(unsettledWords) / count, Double(changedAtLift) / count))
        for (bucket, value) in timeByLength.sorted(by: { $0.key < $1.key }) {
            print(
                "  lecture en direct, \(bucket * Self.pointsPerLengthBucket)+ points : \(value.time / value.count) sur \(value.count) lectures"
            )
        }
        print(
            "  à la levée : affichage = lecture finale \(shownMatchesFinal)/\(phrases), dernière lecture brute = finale \(rawMatchesFinal)/\(phrases), dernière lecture brute juste \(rawRight)/\(phrases)"
        )
        print(
            "  tics : \(ticksInFirstHalf) dans la première moitié du tracé, \(ticksInSecondHalf) dans la seconde ; \(Double(pendingLetters) / Double(updates)) lettres en attente en moyenne"
        )
        print(
            "  tics par rang de mot : "
                + Self.tickRanks.map { "\($0):\(ticksByRank[$0, default: 0])/\(wordsByRank[$0, default: 0])" }.joined(separator: " "))
        print(
            String(
                format: "  fixation : %.2f mots en attente en moyenne pendant le tracé, %.0f %% des mots fixés à la levée",
                Double(tentativeWords) / Double(max(updates, 1)), 100 * Double(settledAtLift) / Double(max(words, 1))))
    }

    private static func differences(_ before: [String], _ after: [String]) -> Int {
        zip(before, after).filter { $0 != $1 }.count
    }
}
