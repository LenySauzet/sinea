import SwiftUI

struct SettingsGroup<Content: View, Footer: View>: View {
    var title: String?
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    init(_ title: String? = nil, @ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer) {
        self.title = title
        self.content = content()
        self.footer = footer()
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.group, style: .continuous)
        VStack(alignment: .leading, spacing: Space.s) {
            if let title {
                Text(title)
                    .textRole(.sectionTitle)
                    .foregroundStyle(Palette.Ink.secondary)
                    .padding(.leading, Space.xs)
                    .accessibilityAddTraits(.isHeader)
            }
            VStack(spacing: 0) {
                Group(subviews: content) { rows in
                    ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                        row
                        if index < rows.count - 1 {
                            Rectangle()
                                .fill(Palette.Line.hairline)
                                .frame(height: 0.5)
                                .padding(.leading, Metrics.SettingsWindow.rowInset)
                        }
                    }
                }
            }
            .background(shape.fill(Palette.Surface.card))
            .overlay(shape.strokeBorder(Palette.Line.hairline, lineWidth: 0.5))
            footer
                .padding(.horizontal, Space.xs)
        }
        .accessibilityElement(children: .contain)
    }
}

extension SettingsGroup where Footer == EmptyView {
    init(_ title: String? = nil, @ViewBuilder content: () -> Content) {
        self.init(title, content: content) { EmptyView() }
    }
}
