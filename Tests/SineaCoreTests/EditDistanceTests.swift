import Testing

@testable import SineaCore

struct EditDistanceTests {
    @Test(arguments: [("", "", 0), ("", "abc", 3), ("abc", "", 3), ("chat", "chats", 1), ("chien", "niche", 4), ("kitten", "sitting", 3)])
    func countsInsertionsDeletionsAndSubstitutions(from source: String, to target: String, distance: Int) {
        #expect(Array(source).editDistance(to: Array(target)) == distance)
    }
}
