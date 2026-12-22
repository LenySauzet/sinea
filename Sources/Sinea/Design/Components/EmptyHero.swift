import SwiftUI

struct EmptyHero<Actions: View>: View {
    static var height: CGFloat { 340 }

    let title: String
    let caption: String
    @ViewBuilder let actions: Actions

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: Space.xl)
            Text(title)
                .displayRole(.step)
                .foregroundStyle(Palette.Ink.primary)
            HStack(spacing: Space.s) { actions }
                .padding(.top, Space.l)
            Spacer(minLength: Space.xl)
            Text(caption)
                .font(.system(size: 13).italic())
                .foregroundStyle(Palette.Ink.secondary)
                .padding(.bottom, Space.l)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .frame(height: Self.height)
    }
}
