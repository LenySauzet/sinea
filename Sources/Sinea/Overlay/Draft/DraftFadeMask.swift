import SwiftUI

struct DraftFadeMask: View {
    static let length = Metrics.draftLineHeight * 1.6

    let top: Double
    let bottom: Double

    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(
                stops: [
                    .init(color: .black.opacity(1 - top), location: 0),
                    .init(color: .black.opacity(1 - top * 0.7), location: 0.45),
                    .init(color: .black, location: 1),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: Self.length)
            Color.black
            LinearGradient(colors: [.black, .black.opacity(1 - bottom)], startPoint: .top, endPoint: .bottom)
                .frame(height: Self.length)
        }
    }
}
