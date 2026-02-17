import SwiftUI

struct MnemonicConfirmView: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        ZStack {
            BW.bg.ignoresSafeArea()

            VStack(spacing: 24) {
                HStack {
                    Button(action: viewModel.previousStep) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(BW.textSecondary)
                            .frame(width: 40, height: 40)
                            .background(BW.elevated)
                            .clipShape(Circle())
                            .overlay(Circle().strokeBorder(BW.border, lineWidth: 1))
                    }
                    Spacer()
                }
                .padding(.horizontal)

                ZStack {
                    Circle()
                        .fill(BW.accent.opacity(0.15))
                        .frame(width: 80, height: 80)
                    Image(systemName: "checkmark.shield")
                        .font(.system(size: 36))
                        .foregroundStyle(BW.accent)
                }

                Text("onboarding.confirm.title")
                    .font(.system(size: 24, weight: .bold, design: .serif))
                    .foregroundStyle(BW.textPrimary)

                Text("onboarding.confirm.subtitle")
                    .font(.system(size: 14))
                    .foregroundStyle(BW.textMuted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                SecureView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(0..<12, id: \.self) { index in
                            HStack {
                                Text("\(index + 1).")
                                    .font(.system(size: 12, weight: .bold).monospacedDigit())
                                    .foregroundStyle(BW.textMuted)
                                    .frame(width: 24)
                                Text(viewModel.inputWords[index])
                                    .font(.system(size: 14, design: .monospaced))
                                    .foregroundStyle(BW.textPrimary)
                                Spacer()
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(BW.card)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .strokeBorder(BW.border, lineWidth: 1)
                            )
                        }
                    }
                    .padding(.horizontal)
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.system(size: 13))
                        .foregroundStyle(.red)
                }

                Spacer()

                Button {
                    Task {
                        await viewModel.saveMnemonic()
                    }
                } label: {
                    if viewModel.isProcessing {
                        ProgressView()
                            .tint(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    } else {
                        Text("onboarding.confirm.save")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(BWPrimaryButtonStyle(disabled: viewModel.isProcessing))
                .disabled(viewModel.isProcessing)
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
    }
}
