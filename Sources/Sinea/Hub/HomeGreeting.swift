import Foundation

nonisolated enum HomeGreeting {
    private static let english = Locale(identifier: "en_GB")

    static func firstName(from fullName: String) -> String? {
        guard let first = fullName.replacingOccurrences(of: "*", with: "").split(whereSeparator: \.isWhitespace).first else { return nil }
        return String(first)
    }

    static func title(fullName: String, isReturning: Bool) -> String {
        switch (firstName(from: fullName), isReturning) {
        case (let name?, true): "Welcome back, *\(name)*"
        case (let name?, false): "Welcome, *\(name)*"
        case (nil, true): "Welcome *back*"
        case (nil, false): "Welcome to *Sinea*"
        }
    }

    static func date(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(english))
    }
}
