import Foundation

public enum Tokenizer {
    public static func words(in text: String) -> [String] {
        text.matches(of: /\p{L}+['’]?/).map { $0.output.lowercased().replacingOccurrences(of: "’", with: "'") }
    }
}
