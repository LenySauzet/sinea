import Foundation

nonisolated struct WhatsNew: Equatable, Sendable {
    struct Feature: Equatable, Identifiable, Sendable {
        let title: String
        let detail: String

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
            if let title { features.append(Feature(title: title, detail: paragraphs.joined(separator: " "))) }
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
