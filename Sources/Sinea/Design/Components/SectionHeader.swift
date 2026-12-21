import SwiftUI

struct SectionHeader: View {
    let title: String
    var detail: String?

    init(_ title: String, detail: String? = nil) {
        self.title = title
        self.detail = detail
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .textRole(.headline)
                .foregroundStyle(Palette.Ink.primary)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Space.m)
            if let detail {
                Text(detail).textRole(.caption).foregroundStyle(Palette.Ink.tertiary)
            }
        }
        .padding(.bottom, Space.m)
    }
}
