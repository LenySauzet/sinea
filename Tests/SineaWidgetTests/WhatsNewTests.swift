import Foundation
import Testing

@testable import Sinea

struct WhatsNewTests {
    private let resources = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Resources")

    @Test func parsesReleasesAndTheirFeatures() {
        let markdown = """
            # What’s New

            ## 0.2.0

            ### Bell
            A new bell
            for notifications.

            ### Pill {capsule}

            Says what matters.

            ## 0.1.0
            ### Home
            Opens on Home.

            ## 0.0.1
            """
        let releases = WhatsNew.parse(markdown)
        #expect(releases.map(\.version) == ["0.2.0", "0.1.0"])
        #expect(
            releases[0].features == [
                .init(title: "Bell", detail: "A new bell for notifications."),
                .init(title: "Pill", detail: "Says what matters.", symbol: "capsule"),
            ])
        #expect(WhatsNew.current(version: "0.1.0", in: releases)?.features.map(\.title) == ["Home"])
        #expect(WhatsNew.current(version: "9.9.9", in: releases)?.version == "0.2.0")
        #expect(WhatsNew.current(version: "0.1.0", in: []) == nil)
    }

    @Test func theBundledNotesCoverTheShippedVersion() throws {
        let text = try String(contentsOf: resources.appending(path: "WhatsNew.md"), encoding: .utf8)
        let plist = resources.appending(path: "../Support/Info.plist")
        let info = try #require(NSDictionary(contentsOf: plist) as? [String: Any])
        let version = try #require(info["CFBundleShortVersionString"] as? String)
        let current = try #require(WhatsNew.parse(text).first)
        #expect(current.version == version)
        #expect(current.features.count >= 3)
        #expect(current.features.allSatisfy { !$0.detail.isEmpty && !$0.title.contains("{") })
    }
}
