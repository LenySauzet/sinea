import Foundation
import Testing

@testable import Sinea

struct KeychainTests {
    @Test func storesReplacesAndRemovesValues() {
        let keychain = Keychain(service: "app.sinea.keyboard.tests.\(UUID().uuidString)")
        defer { keychain.removeAll() }
        #expect(keychain.value(Date.self, for: "trial-start") == nil)
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        #expect(keychain.set(start, for: "trial-start"))
        #expect(keychain.value(Date.self, for: "trial-start") == start)
        #expect(keychain.set(start.addingTimeInterval(60), for: "trial-start"))
        #expect(keychain.value(Date.self, for: "trial-start") == start.addingTimeInterval(60))
        keychain.remove("trial-start")
        #expect(keychain.value(Date.self, for: "trial-start") == nil)
    }

    @Test func removeAllClearsOnlyItsService() {
        let keychain = Keychain(service: "app.sinea.keyboard.tests.\(UUID().uuidString)")
        let other = Keychain(service: "app.sinea.keyboard.tests.\(UUID().uuidString)")
        defer {
            keychain.removeAll()
            other.removeAll()
        }
        keychain.set("a", for: "one")
        keychain.set("b", for: "two")
        other.set("c", for: "one")
        keychain.removeAll()
        #expect(keychain.value(String.self, for: "one") == nil && keychain.value(String.self, for: "two") == nil)
        #expect(other.value(String.self, for: "one") == "c")
    }
}
