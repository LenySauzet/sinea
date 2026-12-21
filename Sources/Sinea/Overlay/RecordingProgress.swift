import SineaCore
import SwiftUI

struct RecordingProgress: View {
    let prompt: PhrasePrompt
    let onExport: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.08))
                    Capsule()
                        .fill(LinearGradient(gradient: Palette.trailGradient, startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(proxy.size.width * prompt.progress, 4))
                }
            }
            .frame(height: 4)
            if prompt.isFinished {
                Button("Export recordings", action: onExport)
                    .buttonStyle(.plain)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Palette.primaryText)
                    .transition(.opacity)
            } else {
                Text("\(prompt.number)/\(prompt.total)")
                    .font(.system(size: 12, weight: .medium).monospacedDigit())
                    .foregroundStyle(Palette.secondaryText)
                    .contentTransition(.numericText(value: Double(prompt.number)))
            }
        }
        .padding(.horizontal, 14)
        .animation(Motion.settle, value: prompt.position)
        .animation(Motion.settle, value: prompt.isFinished)
    }
}
