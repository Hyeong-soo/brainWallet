import SwiftUI

struct OnboardingView: View {
    @State private var viewModel: OnboardingViewModel

    init(appState: AppState) {
        _viewModel = State(initialValue: OnboardingViewModel(appState: appState))
    }

    var body: some View {
        Group {
            switch viewModel.currentStep {
            case .welcome:
                WelcomeView(onNext: viewModel.nextStep)
            case .languageSelection:
                LanguageSelectionView(
                    selectedLanguage: $viewModel.selectedLanguage,
                    onNext: viewModel.nextStep,
                    onBack: viewModel.previousStep
                )
            case .mnemonicInput:
                MnemonicInputView(viewModel: viewModel)
            case .mnemonicConfirm:
                MnemonicConfirmView(viewModel: viewModel)
            case .complete:
                OnboardingCompleteView(onContinue: viewModel.completeOnboarding)
            }
        }
    }
}

// MARK: - Welcome

private struct WelcomeView: View {
    let onNext: () -> Void

    var body: some View {
        ZStack {
            BW.bg.ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(BW.accent.opacity(0.15))
                        .frame(width: 140, height: 140)
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 64))
                        .foregroundStyle(BW.accent)
                }

                VStack(spacing: 12) {
                    Text("BrainWallet")
                        .font(.system(size: 34, weight: .bold, design: .serif))
                        .foregroundStyle(BW.textPrimary)

                    Text("onboarding.welcome.subtitle")
                        .font(.system(size: 16))
                        .foregroundStyle(BW.textMuted)
                        .multilineTextAlignment(.center)
                }

                VStack(alignment: .leading, spacing: 16) {
                    FeatureRow(icon: "lock.shield", text: String(localized: "onboarding.feature.security"))
                    FeatureRow(icon: "brain", text: String(localized: "onboarding.feature.memorize"))
                    FeatureRow(icon: "chart.line.uptrend.xyaxis", text: String(localized: "onboarding.feature.spaced"))
                }
                .padding(.horizontal, 32)

                Spacer()

                Button(action: onNext) {
                    Text("onboarding.start")
                }
                .buttonStyle(BWPrimaryButtonStyle())
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
    }
}

private struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(BW.accent)
                .frame(width: 32)
            Text(text)
                .font(.system(size: 15))
                .foregroundStyle(BW.textSecondary)
        }
    }
}
