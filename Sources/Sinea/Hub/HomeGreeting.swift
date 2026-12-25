import Foundation

nonisolated enum HomeGreeting {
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
}
