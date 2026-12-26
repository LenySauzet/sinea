import SineaCore
import SwiftUI

struct PracticeAttemptList: View {
    let attempts: [PracticeAttempt]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("Recent sentences")
                    .textRole(.headline)
                    .foregroundStyle(Palette.Ink.primary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text("Underlined words were misread")
                    .textRole(.caption)
                    .foregroundStyle(Palette.Ink.tertiary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 6)
            ForEach(Array(attempts.enumerated()), id: \.offset) { index, attempt in
                if index > 0 {
                    Rectangle().fill(Palette.Line.hairline).frame(height: 0.5).padding(.leading, 20)
                }
                PracticeAttemptRow(attempt: attempt)
            }
        }
        .padding(.bottom, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}
