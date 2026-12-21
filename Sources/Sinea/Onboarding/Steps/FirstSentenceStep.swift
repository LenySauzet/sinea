import SwiftUI

struct FirstSentenceStep: View {
    let model: OnboardingModel
    let settings: SettingsStore

    var body: some View {
        Well {
            EmptyView()
        }
        .frame(height: Metrics.Onboarding.stageSize.height)
    }
}
