import SwiftUI

struct AccentedText: View {
    let source: String
    let role: DisplayRole
    var color: Color = Palette.Ink.primary
    var accent: Color?

    init(_ source: String, role: DisplayRole, color: Color = Palette.Ink.primary, accent: Color? = nil) {
        self.source = source
        self.role = role
        self.color = color
        self.accent = accent
    }

    var body: some View {
        Self.runs(of: source).reduce(Text(verbatim: "")) { text, run in
            let piece = Text(verbatim: run.text)
                .font(run.isAccent ? role.accentFont : role.font)
                .foregroundStyle(run.isAccent ? accent ?? color : color)
            return Text("\(text)\(piece)")
        }
        .tracking(role.tracking)
        .lineSpacing(-role.size * 0.08)
        .accessibilityLabel(Self.plain(source))
    }

    static func runs(of source: String) -> [(text: String, isAccent: Bool)] {
        source.split(separator: "*", omittingEmptySubsequences: false).enumerated().compactMap { index, chunk in
            chunk.isEmpty ? nil : (String(chunk), !index.isMultiple(of: 2))
        }
    }

    static func plain(_ source: String) -> String {
        source.replacingOccurrences(of: "*", with: "")
    }
}
