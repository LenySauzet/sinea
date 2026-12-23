import Foundation

nonisolated enum HomeGreeting {
    private static let english = Locale(identifier: "en_GB")

    static func firstName(from fullName: String) -> String? {
        guard let first = fullName.replacingOccurrences(of: "*", with: "").split(whereSeparator: \.isWhitespace).first else { return nil }
        return String(first)
    }

    static func title(fullName: String) -> String {
        firstName(from: fullName).map { "Welcome back, *\($0)*" } ?? "Welcome *back*"
    }

    static func date(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(english))
    }
}
