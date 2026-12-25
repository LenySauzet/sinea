import Foundation

nonisolated struct WhatsNew: Equatable, Sendable {
    struct Feature: Equatable, Identifiable, Sendable {
        let title: String
        let detail: String
        var symbol = "sparkles"

        var id: String { title }
    }

    let version: String
    let features: [Feature]

    static func parse(_ markdown: String) -> [WhatsNew] {
        var releases: [WhatsNew] = []
        var version: String?
        var features: [Feature] = []
        var title: String?
        var paragraphs: [String] = []
        func closeFeature() {
            if let title {
                let symbol = symbol(in: title)
                features.append(
                    Feature(
                        title: symbol.map { String(title.dropLast($0.count + 3)) } ?? title, detail: paragraphs.joined(separator: " "),
                        symbol: symbol ?? "sparkles"))
            }
            title = nil
            paragraphs = []
        }
        func closeRelease() {
            closeFeature()
            if let version, !features.isEmpty { releases.append(WhatsNew(version: version, features: features)) }
            features = []
        }
        for raw in markdown.components(separatedBy: .newlines) {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("### ") {
                closeFeature()
                title = String(line.dropFirst(4))
            } else if line.hasPrefix("## ") {
                closeRelease()
                version = String(line.dropFirst(3))
            } else if !line.isEmpty, !line.hasPrefix("#"), title != nil {
                paragraphs.append(line)
            }
        }
        closeRelease()
        return releases
    }

    private static func symbol(in title: String) -> String? {
        guard title.hasSuffix("}"), let open = title.range(of: " {", options: .backwards) else { return nil }
        let symbol = title[open.upperBound..<title.index(before: title.endIndex)]
        return symbol.isEmpty ? nil : String(symbol)
    }

    static func current(version: String, in releases: [WhatsNew]) -> WhatsNew? {
        releases.first { $0.version == version } ?? releases.first
    }

    @concurrent static func load() async -> WhatsNew? {
        let bundle = Bundle.main
        guard let url = bundle.url(forResource: "WhatsNew", withExtension: "md"), let text = try? String(contentsOf: url, encoding: .utf8)
        else { return nil }
        return current(version: bundle.infoDictionary?["CFBundleShortVersionString"] as? String ?? "", in: parse(text))
    }
}
