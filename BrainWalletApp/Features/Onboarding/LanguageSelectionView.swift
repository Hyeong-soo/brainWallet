import SwiftUI
import BrainWalletCore

struct LanguageSelectionView: View {
    @Binding var selectedLanguage: BIP39Language
    let onNext: () -> Void
    let onBack: () -> Void

    var body: some View {
        ZStack {
            BW.bg.ignoresSafeArea()

            VStack(spacing: 24) {
                HStack {
                    Button(action: onBack) {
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

                Text("onboarding.language.title")
                    .font(.system(size: 24, weight: .bold, design: .serif))
                    .foregroundStyle(BW.textPrimary)

                Text("onboarding.language.subtitle")
                    .font(.system(size: 14))
                    .foregroundStyle(BW.textMuted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(BIP39Language.allCases, id: \.self) { language in
                            LanguageCard(
                                language: language,
                                isSelected: selectedLanguage == language,
                                onTap: { selectedLanguage = language }
                            )
                        }
                    }
                    .padding(.horizontal)
                }

                Button(action: onNext) {
                    Text("common.next")
                }
                .buttonStyle(BWPrimaryButtonStyle())
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
    }
}

private struct LanguageCard: View {
    let language: BIP39Language
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Text(language.displayName)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(BW.textPrimary)
                Text(language.fileName)
                    .font(.system(size: 12))
                    .foregroundStyle(BW.textMuted)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isSelected ? BW.accent.opacity(0.15) : BW.card)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(isSelected ? BW.accent : BW.border, lineWidth: isSelected ? 1.5 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}
