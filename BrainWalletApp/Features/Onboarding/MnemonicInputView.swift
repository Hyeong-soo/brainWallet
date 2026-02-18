import SwiftUI
import BrainWalletCore

struct MnemonicInputView: View {
    @Bindable var viewModel: OnboardingViewModel
    @FocusState private var focusedField: Int?
    @State private var suggestions: [String] = []

    var body: some View {
        ZStack {
            BW.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 12) {
                        // Header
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
                            Text("onboarding.input.title")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(BW.textPrimary)
                            Spacer()
                            Color.clear.frame(width: 40)
                        }
                        .padding(.horizontal)

                        Text("onboarding.input.subtitle")
                            .font(.system(size: 14))
                            .foregroundStyle(BW.textMuted)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)

                        // Autocomplete suggestions
                        if !suggestions.isEmpty, focusedField != nil {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(suggestions, id: \.self) { word in
                                        Button(word) {
                                            if let index = focusedField {
                                                viewModel.inputWords[index] = word
                                                viewModel.validateWord(at: index)
                                                suggestions = []
                                                if index < 11 {
                                                    focusedField = index + 1
                                                } else {
                                                    focusedField = nil
                                                }
                                            }
                                        }
                                        .font(.system(size: 13, design: .monospaced))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 7)
                                        .background(BW.elevated)
                                        .foregroundStyle(BW.textPrimary)
                                        .clipShape(Capsule())
                                        .overlay(Capsule().strokeBorder(BW.border, lineWidth: 1))
                                    }
                                }
                                .padding(.horizontal)
                            }
                            .frame(height: 36)
                        }

                        // Word fields
                        ForEach(0..<12, id: \.self) { index in
                            WordInputRow(
                                index: index,
                                word: $viewModel.inputWords[index],
                                isValid: viewModel.validationErrors[index],
                                isFocused: focusedField == index,
                                focusedField: $focusedField,
                                onChange: {
                                    viewModel.validateWord(at: index)
                                    suggestions = viewModel.autocomplete(prefix: viewModel.inputWords[index])
                                }
                            )
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 4)
                    .padding(.bottom, 8)
                }
                .scrollDismissesKeyboard(.interactively)

                Button(action: viewModel.nextStep) {
                    Text("common.next")
                }
                .buttonStyle(BWPrimaryButtonStyle(disabled: !viewModel.allWordsValid))
                .disabled(!viewModel.allWordsValid)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                focusedField = 0
            }
        }
    }
}

private struct WordInputRow: View {
    let index: Int
    @Binding var word: String
    let isValid: Bool?
    let isFocused: Bool
    var focusedField: FocusState<Int?>.Binding
    let onChange: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text("\(index + 1)")
                .font(.system(size: 12, weight: .bold).monospacedDigit())
                .foregroundStyle(BW.textMuted)
                .frame(width: 24)

            TextField(String(localized: "onboarding.input.placeholder"), text: $word)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textContentType(.none)
                .font(.system(size: 15, design: .monospaced))
                .foregroundStyle(BW.textPrimary)
                .focused(focusedField, equals: index)
                .submitLabel(index < 11 ? .next : .done)
                .onSubmit {
                    if index < 11 {
                        focusedField.wrappedValue = index + 1
                    }
                }
                .onChange(of: word) { _, _ in onChange() }

            if let isValid {
                Image(systemName: isValid ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(isValid ? BW.success : .red)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(BW.card)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(isFocused ? BW.accent : BW.border, lineWidth: isFocused ? 1.5 : 1)
        )
    }
}
