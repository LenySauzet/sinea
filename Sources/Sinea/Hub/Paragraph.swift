import SwiftUI

struct Paragraph: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .textRole(.body)
            .foregroundStyle(Palette.Ink.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}
