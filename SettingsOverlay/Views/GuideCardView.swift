import SwiftUI

struct GuideCardView: View {
    var currentStep: GuideStep? = nil
    var compact: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 12 : 14) {
            ForEach(GuideStep.allCases) { step in
                HStack(alignment: .center, spacing: 12) {
                    Image(systemName: step.icon)
                        .font(.system(size: compact ? 16 : 18, weight: .semibold))
                        .frame(width: 22)
                        .foregroundStyle(.white)

                    guideText(for: step)
                        .font(.system(size: compact ? 16 : 17, weight: .regular))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .opacity(opacity(for: step))
                .accessibilityIdentifier("guide-step-\(step.rawValue)")
            }
        }
        .padding(.horizontal, compact ? 18 : 20)
        .padding(.vertical, compact ? 16 : 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color(red: 0.17, green: 0.17, blue: 0.18))
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("guide-card")
    }

    private func opacity(for step: GuideStep) -> Double {
        guard let currentStep else { return 1 }
        return step.rawValue <= currentStep.rawValue ? 1 : 0.55
    }

    private func guideText(for step: GuideStep) -> Text {
        Text(step.prefix)
            + Text(step.emphasized).fontWeight(.bold)
            + Text(step.suffix)
    }
}

#Preview {
    ZStack {
        Color(white: 0.93)
        GuideCardView()
            .padding()
    }
}
