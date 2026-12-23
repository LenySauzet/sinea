import Foundation
import Testing

@testable import Sinea

struct UpdateCenterTests {
    private let feed = "https://sinea.app/appcast.xml"
    private let key = "pfIShU4dEXqPd5ObYNfDBiQWcXozk7estwzTnF9BamQ="

    @Test func updatesNeedBothAFeedAndAPublicKey() {
        #expect(UpdateConfiguration(info: [:]) == nil)
        #expect(UpdateConfiguration(info: ["SUFeedURL": feed]) == nil)
        #expect(UpdateConfiguration(info: ["SUPublicEDKey": key]) == nil)
        #expect(UpdateConfiguration(info: ["SUFeedURL": feed, "SUPublicEDKey": "  "]) == nil)
        let configuration = UpdateConfiguration(info: ["SUFeedURL": " \(feed) ", "SUPublicEDKey": key])
        #expect(configuration?.feedURL == URL(string: feed))
        #expect(configuration?.publicKey == key)
    }

    @Test func theFeedMustBeSecure() {
        #expect(UpdateConfiguration(info: ["SUFeedURL": "http://sinea.app/appcast.xml", "SUPublicEDKey": key]) == nil)
        #expect(UpdateConfiguration(info: ["SUFeedURL": "appcast.xml", "SUPublicEDKey": key]) == nil)
    }

    @Test func theShippedBundleLeavesUpdatesOff() throws {
        let plist = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Support/Info.plist")
        let info = try #require(NSDictionary(contentsOf: plist) as? [String: Any])
        #expect(UpdateConfiguration(info: info) == nil)
    }

    @Test func anUnconfiguredCenterNeverChecks() {
        let center = UpdateCenter(configuration: nil)
        center.start()
        #expect(!center.isConfigured)
        #expect(!center.canCheck)
        #expect(center.available == nil)
    }

    @Test func releaseNotesBecomeShortHighlights() {
        let html = "<h2>New</h2><ul><li>Faster <b>tracing</b></li><li>Snippets &amp; more</li><li>A</li><li>B</li></ul>"
        #expect(AvailableUpdate.highlights(from: html, format: nil) == ["Faster tracing", "Snippets & more", "A"])
        #expect(AvailableUpdate.highlights(from: "<p>One fix.</p><p>Two.</p>", format: "html") == ["One fix.", "Two."])
        #expect(AvailableUpdate.highlights(from: "# 0.2\n\n- **Home** page\n* Bell", format: "markdown") == ["Home page", "Bell"])
        #expect(AvailableUpdate.highlights(from: "Line one\n\n  Line   two ", format: "plain-text") == ["Line one", "Line two"])
        #expect(AvailableUpdate(version: "0.2.0", notes: nil, format: nil).highlights.isEmpty)
    }
}
