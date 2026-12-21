import Foundation

enum LanguageFixture {
    static let words = ["le", "chat", "telle", "lent"]

    static var data: Data {
        var data = Data("GLM1".utf8)
        append(UInt32(20), to: &data)
        append(UInt32(words.count), to: &data)
        append(Float(-2), to: &data)
        let list = Data(words.joined(separator: "\n").utf8)
        append(UInt32(list.count), to: &data)
        data.append(list)
        for score in [-1.0, -2.0, -3.0, -6.0] as [Float] { append(score, to: &data) }
        let le: UInt64 = 3
        let chat: UInt64 = 4
        let telle: UInt64 = 5
        let tables: [[(UInt64, Float)]] = [
            [((2 << 20) | le, -0.3), ((le << 20) | chat, -0.5), ((chat << 20) | telle, -0.7)],
            [((((2 << 20) | 2) << 20) | le, -0.2), ((((2 << 20) | le) << 20) | chat, -0.5)],
            [],
        ]
        for table in tables {
            append(UInt64(table.count), to: &data)
            for (key, _) in table { append(key, to: &data) }
            for (_, score) in table { append(Float16(score), to: &data) }
        }
        return data
    }

    static func frames(for keys: String) -> [[Float]] {
        var frames: [[Float]] = []
        for character in keys {
            let index = Int(character.asciiValue! - 97) + 1
            for _ in 0..<2 {
                var frame = [Float](repeating: -20, count: 27)
                frame[index] = -0.05
                frames.append(frame)
            }
            var blank = [Float](repeating: -20, count: 27)
            blank[0] = -0.05
            frames.append(blank)
        }
        return frames
    }

    private static func append<Value: BitwiseCopyable>(_ value: Value, to data: inout Data) {
        withUnsafeBytes(of: value) { data.append(contentsOf: $0) }
    }
}
