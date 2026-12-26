import SwiftUI

struct StatCard: View {
    let figure: String
    let value: Double
    var unit: String?
    let label: String
    var delta: String?
    var basis: String?

    init(
        _ figure: String, value: Double, unit: String? = nil, label: String, delta: String? = nil, basis: String? = nil
    ) {
        self.figure = figure
        self.value = value
        self.unit = unit
        self.label = label
        self.delta = delta
        self.basis = basis
    }

    var body: some View {
        card
            .modifier(OptionalTooltip(text: basis))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(label): \(figure)\(unit.map { " \($0)" } ?? "")")
            .accessibilityValue(delta.map { "Up \($0)" } ?? "")
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(figure)
                    .displayRole(.figure)
                    .foregroundStyle(Palette.Ink.primary)
                    .slidingNumber(value)
                if let unit {
                    Text(unit).displayRole(.unit).foregroundStyle(Palette.Ink.secondary)
                }
                Spacer(minLength: Space.s)
                if let delta {
                    DeltaChip(text: delta)
                }
            }
            .lineLimit(1)
            Text(label)
                .textRole(.callout)
                .foregroundStyle(Palette.Ink.secondary)
                .lineLimit(1)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .hoverFill()
    }
}

private struct OptionalTooltip: ViewModifier {
    let text: String?

    func body(content: Content) -> some View {
        if let text {
            content.richTooltip(text, alignment: .bottomLeading)
        } else {
            content
        }
    }
}
