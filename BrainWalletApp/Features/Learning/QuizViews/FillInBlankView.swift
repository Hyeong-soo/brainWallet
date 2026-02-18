import SwiftUI
import BrainWalletCore

struct FillInBlankView: View {
    let question: QuizQuestion
    let blankedPositions: [Int]
    let choices: [String]?
    let allWords: [MnemonicWord]
    let displayPositions: [Int]
    let onSubmit: ([String]) -> Void

    @State private var answers: [Int: String] = [:]
    @State private var selectedBlank: Int?
    @FocusState private var focusedPosition: Int?

    var body: some View {
        VStack(spacing: 0) {
            titleSection
            wordGrid
            if let choices {
                choiceSection(choices)
            }
            submitSection
        }
        .background(BW.bg)
        .onAppear {
            selectedBlank = blankedPositions.first
        }
    }

    // MARK: - Title

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("quiz.fillblank.title")
                .font(.system(size: 22, weight: .semibold, design: .serif))
                .foregroundStyle(BW.textPrimary)
            if choices != nil {
                Text("quiz.fillblank.hint")
                    .font(.system(size: 13))
                    .foregroundStyle(BW.textMuted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
    }

    // MARK: - Word Grid

    private var wordGrid: some View {
        ScrollView {
            LazyVStack(spacing: 6) {
                ForEach(displayPositions, id: \.self) { position in
                    wordRow(for: position)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func wordRow(for position: Int) -> some View {
        let isBlank = blankedPositions.contains(position)
        let isSelected = isBlank && selectedBlank == position
        let isFilled = isBlank && answers[position] != nil

        return HStack(spacing: 12) {
            Text("\(position + 1)")
                .font(.system(size: 12, weight: .bold).monospacedDigit())
                .foregroundStyle(isSelected ? BW.accentLight : BW.textMuted)
                .frame(width: 20)

            if isBlank {
                if choices != nil {
                    blankSlotContent(for: position, isFilled: isFilled, isSelected: isSelected)
                } else {
                    TextField("...", text: Binding(
                        get: { answers[position] ?? "" },
                        set: { answers[position] = $0 }
                    ))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textContentType(.none)
                    .font(.system(size: 15, design: .monospaced))
                    .foregroundStyle(BW.textPrimary)
                    .focused($focusedPosition, equals: position)
                }
            } else {
                Text(allWords.first { $0.position == position }?.word ?? "")
                    .font(.system(size: 15, design: .monospaced))
                    .foregroundStyle(BW.textPrimary)
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(blankBackground(for: position))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(isSelected ? BW.accent : Color.clear, lineWidth: 1.5)
        )
        .onTapGesture {
            guard isBlank, choices != nil else { return }
            handleBlankTap(position)
        }
    }

    @ViewBuilder
    private func blankSlotContent(for position: Int, isFilled: Bool, isSelected: Bool) -> some View {
        if let word = answers[position] {
            HStack(spacing: 6) {
                Text(word)
                    .font(.system(size: 15, design: .monospaced))
                    .foregroundStyle(BW.success)
                Spacer()
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(BW.textDim)
            }
        } else {
            HStack {
                Text(isSelected ? String(localized: "quiz.fillblank.select") : "???")
                    .font(.system(size: 15, design: .monospaced))
                    .foregroundStyle(isSelected ? BW.accentLight : BW.textDim)
                Spacer()
            }
        }
    }

    // MARK: - Choices

    private func choiceSection(_ choices: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("quiz.fillblank.choose")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(BW.textMuted)
                .padding(.horizontal, 4)

            FlowLayout(spacing: 8) {
                ForEach(choices, id: \.self) { word in
                    let isUsed = answers.values.contains(word)
                    Button {
                        handleChoiceTap(word)
                    } label: {
                        Text(word)
                            .font(.system(size: 13, design: .monospaced))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(isUsed ? BW.elevated : BW.elevated.opacity(0.8))
                            .foregroundStyle(isUsed ? BW.textDim : BW.textPrimary)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule()
                                    .strokeBorder(isUsed ? Color.clear : BW.border, lineWidth: 1)
                            )
                    }
                    .disabled(isUsed)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }

    // MARK: - Submit

    private var submitSection: some View {
        Button(action: submit) {
            Text("common.submit")
        }
        .buttonStyle(BWPrimaryButtonStyle(disabled: !allBlanksFilled))
        .disabled(!allBlanksFilled)
        .padding(.horizontal, 24)
        .padding(.bottom, 34)
        .padding(.top, 8)
    }

    // MARK: - Logic

    private func blankBackground(for position: Int) -> Color {
        guard blankedPositions.contains(position) else {
            return BW.card
        }
        if selectedBlank == position {
            return BW.accent.opacity(0.15)
        }
        if answers[position] != nil {
            return BW.success.opacity(0.08)
        }
        return BW.accent.opacity(0.05)
    }

    private func handleBlankTap(_ position: Int) {
        if answers[position] != nil {
            answers[position] = nil
            selectedBlank = position
            HapticFeedback.light()
        } else {
            selectedBlank = position
            HapticFeedback.selection()
        }
    }

    private func handleChoiceTap(_ word: String) {
        let target = selectedBlank ?? blankedPositions.first(where: { answers[$0] == nil })
        guard let blank = target else { return }

        answers[blank] = word
        HapticFeedback.selection()
        selectedBlank = blankedPositions.first(where: { answers[$0] == nil })
    }

    private var allBlanksFilled: Bool {
        blankedPositions.allSatisfy { pos in
            guard let answer = answers[pos] else { return false }
            return !answer.isEmpty
        }
    }

    private func submit() {
        let orderedAnswers = blankedPositions.map { answers[$0] ?? "" }
        onSubmit(orderedAnswers)
    }
}
