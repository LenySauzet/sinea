import Foundation

struct ProgressFigure: Identifiable {
    enum Format {
        case percent
        case compact
        case speed
    }

    let format: Format
    let value: Double?
    let label: String
    var delta: String?
    var spokenDelta: String?
    let basis: String

    var id: Format { format }

    var name: String {
        switch format {
        case .percent: "firstTry"
        case .compact: "words"
        case .speed: "speed"
        }
    }

    func figure(_ shown: Double?) -> String {
        guard let shown else { return "–" }
        switch format {
        case .percent: return DisplayFormat.count(DisplayFormat.percentage(shown))
        case .compact where shown >= 10_000:
            return (shown / 1_000).formatted(.number.precision(.fractionLength(1)).locale(DisplayFormat.numbers))
        case .compact, .speed: return DisplayFormat.count(Int(shown.rounded()))
        }
    }

    func unit(_ shown: Double?) -> String? {
        guard shown != nil else { return nil }
        switch format {
        case .percent: return "%"
        case .compact: return (shown ?? 0) >= 10_000 ? "K" : nil
        case .speed: return "wpm"
        }
    }
}
