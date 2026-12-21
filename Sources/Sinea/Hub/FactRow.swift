import SwiftUI

struct FactRow: View {
    let facts: [ProgressFact]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(facts.enumerated()), id: \.element.id) { index, fact in
                if index > 0 {
                    Divider().frame(height: 34).padding(.horizontal, Space.xl)
                }
                VStack(alignment: .leading, spacing: 3) {
                    HStack(alignment: .firstTextBaseline, spacing: Space.xs) {
                        Text(fact.value).textRole(.figure).foregroundStyle(Palette.Ink.primary)
                        if let unit = fact.unit {
                            Text(unit).textRole(.callout).foregroundStyle(Palette.Ink.secondary)
                        }
                    }
                    Text(fact.label).textRole(.caption).foregroundStyle(Palette.Ink.tertiary)
                }
                .fixedSize()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(fact.label): \(fact.value) \(fact.unit ?? "")")
            }
        }
    }
}
