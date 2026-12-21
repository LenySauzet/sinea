import SwiftUI

struct TrackpadStep: View {
    let model: OnboardingModel
    let settings: SettingsStore
    let permissions: PermissionCenter

    var body: some View {
        Well {
            EmptyView()
        }
        .frame(height: Metrics.Onboarding.stageSize.height)
    }
}
