import SwiftUI

struct DoneStep: View {
    let model: OnboardingModel
    let settings: SettingsStore
    let openHub: (HubSection) -> Void

    var body: some View {
        Card(padding: 0) {
            VStack(spacing: 0) {
                row(.practice, detail: "A few sentences a day build speed and accuracy")
                Divider().padding(.leading, Space.l)
                row(.gestures, detail: "Every swipe, tap and key, with a short demo")
            }
        }
    }

    private func row(_ section: HubSection, detail: String) -> some View {
        Button {
            openHub(section)
        } label: {
            HStack(spacing: Space.m) {
                Image(systemName: section.symbol).frame(width: 20).foregroundStyle(Palette.Ink.secondary)
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text(section.title).textRole(.headline).foregroundStyle(Palette.Ink.primary)
                    Text(detail).textRole(.callout).foregroundStyle(Palette.Ink.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Palette.Ink.tertiary)
            }
            .padding(Space.l)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
