import Foundation
import SineaCore
import Testing

struct KeyboardGeometryTests {
    private struct Geometry: Decodable {
        let layout: String
        let centers: [String: [Float]]
    }

    @Test func appKeyboardMatchesTheGeometryTheModelLearned() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../../Resources/Flow/keyboard.json")
        let geometry = try JSONDecoder().decode(Geometry.self, from: Data(contentsOf: file))
        let layout = KeyboardLayout.make(try #require(LayoutID(rawValue: geometry.layout)))
        let letters = layout.keys.compactMap { key in key.letter.map { (String($0), key.center) } }
        #expect(letters.count == geometry.centers.count)
        for (letter, center) in letters {
            let learned = try #require(geometry.centers[letter])
            #expect(abs(center.x - learned[0]) < 0.001 && abs(center.y - learned[1]) < 0.001, "\(letter)")
        }
    }
}
