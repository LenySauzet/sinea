import SwiftUI

struct StatCard: View {
    let figure: String
    let value: Double
    var unit: String?
    let label: String
    var delta: String?
    var basis: String?
    var fill = HoverFill<RoundedRectangle>.Kind.card
    @State private var showsDelta = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(
        _ figure: String, value: Double, unit: String? = nil, label: String, delta: String? = nil, basis: String? = nil,
        fill: HoverFill<RoundedRectangle>.Kind = .card
    ) {
        self.figure = figure
        self.value = value
        self.unit = unit
        self.label = label
        self.delta = delta
        self.basis = basis
        self.fill = fill
    }

    var body: some View {
        card
            .modifier(OptionalTooltip(text: basis))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(label): \(figure)\(unit.map { " \($0)" } ?? "")")
            .accessibilityValue(delta.map { "Up \($0)" } ?? "")
            .task {
                guard delta != nil, !showsDelta else { return }
                if !reduceMotion { try? await Task.sleep(for: .seconds(Motion.deltaDelay)) }
                withAnimation(Motion.adaptive(Motion.chip, reduceMotion: reduceMotion)) { showsDelta = true }
            }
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
                    DeltaChip(text: delta).opacity(showsDelta ? 1 : 0)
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
        .hoverFill(fill)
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
