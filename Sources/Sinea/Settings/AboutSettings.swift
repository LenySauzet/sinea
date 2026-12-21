import SwiftUI

struct AboutSettings: View {
    let openHelp: () -> Void

    private var info: [String: Any] {
        Bundle.main.infoDictionary ?? [:]
    }

    private var version: String {
        let short = info["CFBundleShortVersionString"] as? String ?? "0.1.0"
        let build = info["CFBundleVersion"] as? String ?? "1"
        return "Version \(short) (\(build))"
    }

    var body: some View {
        SettingsPane {
            SettingsGroup {
                VStack(spacing: Space.s) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .frame(width: 96, height: 96)
                        .accessibilityHidden(true)
                    Text("Sinea").displayRole(.wordmark).foregroundStyle(Palette.Ink.primary)
                    Text(version).textRole(.caption).foregroundStyle(Palette.Ink.secondary).textSelection(.enabled)
                    Text("Write by swiping on your trackpad.").font(.system(size: 13)).foregroundStyle(Palette.Ink.secondary)
                    Button("Sinea Help", action: openHelp)
                        .buttonStyle(.pill(.ghost, size: .small))
                        .padding(.top, Space.s)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Space.xl)
            }
            SettingsGroup("Acknowledgements") {
                credit(
                    "Tatoeba", url: "https://tatoeba.org",
                    detail: "French sentences for whole-sentence tracing, by the Tatoeba contributors. CC BY 2.0 FR.")
                credit(
                    "OpenSubtitles, via OPUS", url: "https://opus.nlpl.eu/OpenSubtitles/corpus/version/OpenSubtitles",
                    detail: "French subtitles for the sentence model. P. Lison and J. Tiedemann, LREC 2016.")
                credit(
                    "FrequencyWords", url: "https://github.com/hermitdave/FrequencyWords",
                    detail: "English and French word lists, by Hermit Dave. CC BY-SA 4.0.")
                credit(
                    "Instrument Serif", url: "https://github.com/Instrument/instrument-serif",
                    detail: "Display typeface, by Instrument. SIL Open Font License 1.1.")
            }
            SettingsGroup {
                credit(
                    "Licence", url: "https://polyformproject.org/licenses/noncommercial/1.0.0",
                    detail: "PolyForm Noncommercial 1.0.0. Word lists keep their own licence.")
            } footer: {
                Text("© 2026")
                    .textRole(.caption)
                    .foregroundStyle(Palette.Ink.tertiary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func credit(_ title: String, url: String, detail: String) -> some View {
        SettingsRow(title, detail: detail) {
            if let link = URL(string: url) {
                Link(destination: link) {
                    Image(systemName: "arrow.up.right")
                }
                .buttonStyle(.icon())
                .richTooltip("Open website")
                .accessibilityLabel("Open \(title) website")
            }
        }
    }
}
