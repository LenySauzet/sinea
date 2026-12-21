import SwiftUI

struct StepIndicator: View {
    let model: OnboardingModel

    var body: some View {
        HStack(spacing: 5) {
            ForEach(OnboardingStep.allCases) { step in
                Capsule(style: .continuous)
                    .fill(fill(step))
                    .frame(
                        width: step == model.step ? Metrics.Onboarding.currentStepMarkWidth : Metrics.Onboarding.stepMark.width,
                        height: Metrics.Onboarding.stepMark.height)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(model.step.rawValue + 1) of \(OnboardingStep.allCases.count)")
    }

    private func fill(_ step: OnboardingStep) -> Color {
        if step == model.step { return Palette.Violet.v400 }
        return model.isDone(step) ? .white.opacity(0.5) : .white.opacity(0.14)
    }
}
