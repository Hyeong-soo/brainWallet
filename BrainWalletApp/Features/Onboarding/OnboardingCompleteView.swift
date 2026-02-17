import SwiftUI

struct OnboardingCompleteView: View {
    let onContinue: () -> Void
    @State private var showCheckmark = false

    var body: some View {
        ZStack {
            BW.bg.ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(BW.success.opacity(0.15))
                        .frame(width: 140, height: 140)
                        .scaleEffect(showCheckmark ? 1.0 : 0.5)
                        .opacity(showCheckmark ? 1.0 : 0)
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 72))
                        .foregroundStyle(BW.success)
                        .scaleEffect(showCheckmark ? 1.0 : 0.3)
                        .opacity(showCheckmark ? 1.0 : 0)
                }

                VStack(spacing: 12) {
                    Text("onboarding.complete.title")
                        .font(.system(size: 28, weight: .bold, design: .serif))
                        .foregroundStyle(BW.textPrimary)
                    Text("onboarding.complete.subtitle")
                        .font(.system(size: 15))
                        .foregroundStyle(BW.textMuted)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                Spacer()

                Button(action: onContinue) {
                    Text("onboarding.complete.continue")
                }
                .buttonStyle(BWPrimaryButtonStyle())
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                showCheckmark = true
            }
            HapticFeedback.success()
        }
    }
}
