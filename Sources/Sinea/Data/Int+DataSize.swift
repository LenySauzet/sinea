import Foundation

extension Int {
    func dataSize(locale: Locale = Locale(identifier: "en_US")) -> String {
        self > 0 ? Int64(self).formatted(.byteCount(style: .file).locale(locale)) : "None"
    }
}
