import SwiftUI

struct StepIndicator: View {
    let model: OnboardingModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 6) {
            ForEach(OnboardingStep.allCases) { step in
                Capsule(style: .continuous)
                    .fill(fill(step))
                    .frame(
                        width: step == model.step ? Metrics.Onboarding.currentStepMarkWidth : Metrics.Onboarding.stepMark.width,
                        height: Metrics.Onboarding.stepMark.height)
            }
        }
        .animation(reduceMotion ? Motion.reduced : Motion.selection, value: model.step)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(model.step.rawValue + 1) of \(OnboardingStep.allCases.count)")
    }

    private func fill(_ step: OnboardingStep) -> Color {
        if step == model.step { return .white }
        return model.isDone(step) ? .white.opacity(0.5) : .white.opacity(0.22)
    }
}
