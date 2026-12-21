import SwiftUI

struct PracticeSection: View {
    let permissions: PermissionCenter
    let actions: HubActions

    var body: some View {
        HubPage {
            Card {
                VStack(alignment: .leading, spacing: Space.m) {
                    if actions.isPracticing() {
                        Text("Practice is open in the keyboard").textRole(.body).foregroundStyle(Palette.Ink.primary)
                        Button("Stop", action: actions.togglePractice)
                    } else if let reason = permissions.availability(of: .recordPhrases).reason {
                        Text(reason).textRole(.body).foregroundStyle(Palette.Ink.secondary)
                    } else {
                        Button("Start Practice", action: actions.togglePractice).buttonStyle(.borderedProminent)
                    }
                }
            }
            Text(
                "Each sentence you trace teaches Sinea how you write, so whole-sentence tracing gets more accurate. Recordings stay on this Mac unless you export them."
            )
            .textRole(.body)
            .foregroundStyle(Palette.Ink.secondary)
        }
        .toolbar {
            Button("Export Recordings…", action: actions.exportRecordings)
                .disabled(!actions.hasRecordings())
        }
    }
}
