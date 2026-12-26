import CoreGraphics

nonisolated struct TrackpadLayout: Equatable, Sendable {
    static let stage = CGSize(width: 404, height: 212)
    static let padHeight: CGFloat = 176
    static let aspect: CGFloat = 0.62
    static let cornerRadius: CGFloat = 18

    let pad: CGRect
    let rows: [String]

    init(pad: CGRect, rows: [String] = ["qwertyuiop", "asdfghjkl", "zxcvbnm"]) {
        self.pad = pad
        self.rows = rows
    }

    init(stage: CGSize, rows: [String] = ["qwertyuiop", "asdfghjkl", "zxcvbnm"]) {
        let height = min(Self.padHeight, stage.height * 0.84)
        let width = min(stage.width * 0.84, height / Self.aspect)
        self.init(pad: CGRect(x: (stage.width - width) / 2, y: (stage.height - height) / 2, width: width, height: height), rows: rows)
    }

    var center: CGPoint { CGPoint(x: pad.midX, y: pad.midY) }

    var keyPitch: CGFloat { (pad.width - 28) / CGFloat(rows.map(\.count).max() ?? 10) }

    var keySize: CGFloat { keyPitch - 4 }

    func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        CGPoint(x: pad.midX + x * pad.width, y: pad.midY + y * pad.height)
    }

    func keyCenter(_ letter: Character) -> CGPoint? {
        let rowIndents: [CGFloat] = [0, 0.5, 1.5]
        let top = pad.minY + pad.height * 0.22
        let left = pad.midX - keyPitch * CGFloat(rows.map(\.count).max() ?? 10) / 2
        for (row, letters) in rows.enumerated() {
            guard let column = letters.firstIndex(of: letter).map({ letters.distance(from: letters.startIndex, to: $0) }) else {
                continue
            }
            let indent = row < rowIndents.count ? rowIndents[row] : 0
            let rowIndent = letters.count == 10 && row == 1 ? 0 : indent
            return CGPoint(
                x: left + keyPitch * (CGFloat(column) + 0.5 + rowIndent), y: top + CGFloat(row) * keyPitch * 1.1)
        }
        return nil
    }

    var keys: [(letter: Character, center: CGPoint)] {
        rows.flatMap { row in row.compactMap { letter in keyCenter(letter).map { (letter, $0) } } }
    }
}
