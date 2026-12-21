import SwiftUI

struct SummonStep: View {
    let settings: SettingsStore
    let permissions: PermissionCenter

    var body: some View {
        Well {
            EmptyView()
        }
        .frame(height: Metrics.Onboarding.stageSize.height)
    }
}
