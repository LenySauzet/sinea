import Foundation

extension Int {
    func dataSize(locale: Locale = DisplayFormat.numbers) -> String {
        self > 0 ? Int64(self).formatted(.byteCount(style: .file).locale(locale)) : "None"
    }
}
