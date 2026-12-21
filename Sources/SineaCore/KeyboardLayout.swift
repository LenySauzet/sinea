import simd

public enum LayoutID: String, Sendable, Codable, CaseIterable {
    case azerty
    case qwerty
}

public struct KeyboardLayout: Sendable {
    public let id: LayoutID
    public let keys: [Key]
    public let size = Point(10.25, 4)

    private static let rowAspect = Point(1, 1.15)

    private let lettersByCharacter: [Character: Key]

    private init(id: LayoutID, keys: [Key]) {
        self.id = id
        self.keys = keys
        lettersByCharacter = Dictionary(uniqueKeysWithValues: keys.compactMap { key in key.letter.map { ($0, key) } })
    }

    public static func make(_ id: LayoutID) -> KeyboardLayout {
        var rows = RowBuilder()
        switch id {
        case .azerty:
            rows.letters("azertyuiop", row: 0, from: 0)
            rows.letters("qsdfghjklm", row: 1, from: 0.25)
            rows.add(.shift, row: 2, from: 0)
            rows.letters("wxcvbn", row: 2, from: 1)
            rows.add(.symbol("'"), row: 2, from: 7)
            rows.add(.symbol("-"), row: 2, from: 8)
        case .qwerty:
            rows.letters("qwertyuiop", row: 0, from: 0)
            rows.letters("asdfghjkl", row: 1, from: 0.25)
            rows.add(.symbol("'"), row: 1, from: 9.25)
            rows.add(.shift, row: 2, from: 0)
            rows.letters("zxcvbnm", row: 2, from: 1)
            rows.add(.symbol("-"), row: 2, from: 8)
        }
        rows.add(.backspace, row: 2, from: 9, width: 1.25)
        rows.add(.symbol(","), row: 3, from: 0, width: 1.25)
        rows.add(.space, row: 3, from: 1.25, width: 5.75)
        rows.add(.symbol("."), row: 3, from: 7)
        rows.add(.symbol("?"), row: 3, from: 8)
        rows.add(.newline, row: 3, from: 9, width: 1.25)
        return KeyboardLayout(id: id, keys: rows.keys)
    }

    public func key(at point: Point) -> Key? {
        keys.first { $0.contains(point) }
    }

    public func trace(for word: String, spacing: Float = 0.1) -> [Point] {
        let centers = word.gesturePath.compactMap { key(for: $0)?.center }
        guard centers.count > 1 else { return centers }
        return Polyline.resample(centers, count: max(2, Int((Polyline.length(of: centers) / spacing).rounded())))
    }

    public func key(for letter: Character) -> Key? {
        lettersByCharacter[letter]
    }

    func letters(near point: Point, within radius: Float) -> [Character] {
        let nearby = lettersByCharacter.values
            .filter { simd_length(($0.center - point) * Self.rowAspect) < radius }
            .compactMap(\.letter)
        if !nearby.isEmpty { return nearby }
        let closest = lettersByCharacter.values.min { simd_distance($0.center, point) < simd_distance($1.center, point) }
        return closest?.letter.map { [$0] } ?? []
    }
}

private struct RowBuilder {
    private(set) var keys: [Key] = []

    mutating func add(_ role: Key.Role, row: Int, from x: Float, width: Float = 1) {
        keys.append(Key(id: keys.count, role: role, origin: Point(x, Float(row)), width: width))
    }

    mutating func letters(_ letters: String, row: Int, from x: Float) {
        for (offset, letter) in letters.enumerated() {
            add(.letter(letter), row: row, from: x + Float(offset))
        }
    }
}
