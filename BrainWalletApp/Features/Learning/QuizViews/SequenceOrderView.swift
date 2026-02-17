import SwiftUI
import BrainWalletCore

struct SequenceOrderView: View {
    let question: QuizQuestion
    let allWords: [MnemonicWord]
    let onSubmit: ([String]) -> Void

    @State private var shuffledWords: [String] = []
    @State private var orderedWords: [String?] = []
    @State private var selectedSlot: Int?

    var body: some View {
        VStack(spacing: 0) {
            titleSection
            slotsSection
            wordsSection
            submitButton
        }
        .background(BW.bg)
        .onAppear {
            shuffledWords = question.correctAnswers.shuffled()
            orderedWords = Array(repeating: nil, count: question.correctAnswers.count)
            selectedSlot = 0
        }
    }

    // MARK: - Title

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("quiz.sequence.title")
                .font(.system(size: 22, weight: .semibold, design: .serif))
                .foregroundStyle(BW.textPrimary)
            Text("quiz.sequence.subtitle")
                .font(.system(size: 13))
                .foregroundStyle(BW.textMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
    }

    // MARK: - Slots

    private var slotsSection: some View {
        ScrollView {
            VStack(spacing: 6) {
                ForEach(0..<question.correctAnswers.count, id: \.self) { index in
                    slotRow(for: index)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func slotRow(for index: Int) -> some View {
        let isSelected = selectedSlot == index
        return HStack(spacing: 12) {
            Text("\(question.targetPositions[index] + 1)")
                .font(.system(size: 12, weight: .bold).monospacedDigit())
                .foregroundStyle(isSelected ? BW.accentLight : BW.textMuted)
                .frame(width: 24)

            slotContent(for: index)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(slotBackground(for: index))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(isSelected ? BW.accent : Color.clear, lineWidth: 1.5)
        )
        .onTapGesture {
            handleSlotTap(index)
        }
    }

    @ViewBuilder
    private func slotContent(for index: Int) -> some View {
        if let word = orderedWords[safe: index] ?? nil {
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
                Text(selectedSlot == index ? String(localized: "quiz.sequence.select") : "...")
                    .font(.system(size: 15, design: .monospaced))
                    .foregroundStyle(selectedSlot == index ? BW.accentLight : BW.textDim)
                Spacer()
            }
        }
    }

    // MARK: - Word Chips

    private var wordsSection: some View {
        FlowLayout(spacing: 8) {
            ForEach(shuffledWords, id: \.self) { word in
                wordChip(for: word)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }

    private func wordChip(for word: String) -> some View {
        let isUsed = orderedWords.contains(word)
        return Button {
            handleWordTap(word)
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

    // MARK: - Submit

    private var submitButton: some View {
        Button(action: {
            onSubmit(orderedWords.compactMap { $0 })
        }) {
            Text("common.submit")
        }
        .buttonStyle(BWPrimaryButtonStyle(disabled: !allSlotsFilled))
        .disabled(!allSlotsFilled)
        .padding(.horizontal, 24)
        .padding(.bottom, 34)
        .padding(.top, 8)
    }

    // MARK: - Logic

    private func slotBackground(for index: Int) -> Color {
        if selectedSlot == index {
            return BW.accent.opacity(0.15)
        }
        if (orderedWords[safe: index] ?? nil) != nil {
            return BW.success.opacity(0.08)
        }
        return BW.accent.opacity(0.05)
    }

    private func handleSlotTap(_ index: Int) {
        if (orderedWords[safe: index] ?? nil) != nil {
            orderedWords[index] = nil
            selectedSlot = index
            HapticFeedback.light()
        } else {
            selectedSlot = index
            HapticFeedback.selection()
        }
    }

    private func handleWordTap(_ word: String) {
        let target = selectedSlot ?? orderedWords.firstIndex(where: { $0 == nil })
        guard let slot = target, slot < orderedWords.count else { return }

        orderedWords[slot] = word
        HapticFeedback.selection()
        selectedSlot = orderedWords.firstIndex(where: { $0 == nil })
    }

    private var allSlotsFilled: Bool {
        orderedWords.allSatisfy { $0 != nil }
    }
}

// Safe array subscript
extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

// Simple flow layout for word chips
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }

        return (CGSize(width: maxWidth, height: y + rowHeight), positions)
    }
}
