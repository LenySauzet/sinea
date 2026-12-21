import SwiftUI

struct WelcomeView: View {
    private struct Step: Identifiable {
        let symbol: String
        let title: String
        let detail: String

        var id: String { title }
    }

    let settings: SettingsStore
    let onFinish: (_ launchesAtLogin: Bool) -> Void

    @State private var launchesAtLogin = true
    @State private var canInsert = TextInserter.canInsert

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Sinea")
                    .font(.system(size: 26, weight: .semibold))
                Text("Write by swiping on the trackpad, over any app.")
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 16) {
                ForEach(steps) { step in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Image(systemName: step.symbol)
                            .frame(width: 20)
                            .foregroundStyle(LinearGradient(gradient: Palette.trailGradient, startPoint: .leading, endPoint: .trailing))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(step.title).fontWeight(.medium)
                            Text(step.detail).foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Divider()

            HStack {
                Text("Typing into apps")
                Spacer()
                if canInsert {
                    Label("Allowed", systemImage: "checkmark").foregroundStyle(.secondary)
                } else {
                    Button("Allow…") { canInsert = TextInserter.requestAccess() }
                }
            }
            Toggle("Open Sinea at login", isOn: $launchesAtLogin)

            HStack {
                Spacer()
                Button("Get Started") { onFinish(launchesAtLogin) }
                    .keyboardShortcut(.defaultAction)
                    .controlSize(.large)
            }
        }
        .padding(28)
        .frame(width: 440)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            canInsert = TextInserter.canInsert
        }
    }

    private var steps: [Step] {
        [
            Step(
                symbol: "capsule.bottomhalf.filled", title: "Open",
                detail: "Swipe down with three fingers, press \(settings.shortcut.title), or swipe up with two fingers on the pill."),
            Step(
                symbol: "scribble", title: "Trace",
                detail:
                    "Point at the first letter, tap, then trace the word or the whole sentence and lift your finger. Click a key to type it."
            ),
            Step(symbol: "arrow.up", title: "Send", detail: "Swipe up with two fingers: the text is cleaned up, then typed into your app."),
            Step(
                symbol: "hand.tap", title: "Correct",
                detail:
                    "Click a word to see its alternatives. Swipe left with two fingers to delete a word, right to undo. Rest two fingers to move the cursor freely."
            ),
        ]
    }
}
