import Foundation
import Testing

@testable import SineaCore

struct PersonalModelTests {
    @Test func suggestsWordsThatUsuallyFollow() {
        var model = PersonalModel()
        model.learn(["bonne", "journée", "bonne", "journée", "bonne", "nuit", "bonne", "nuit", "bonne", "nuit"])
        #expect(model.followers(of: "Bonne", limit: 2) == ["nuit", "journée"])
    }
}
