import Testing

@testable import Sinea

struct HubModelTests {
    @Test func remembersTheLastSection() {
        let defaults = MemoryDefaults()
        #expect(HubModel(defaults: defaults).section == .progress)
        HubModel(defaults: defaults).section = .gestures
        #expect(HubModel(defaults: defaults).section == .gestures)
    }
}
