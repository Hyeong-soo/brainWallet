import SwiftUI
import BrainWalletCore

struct LearningSessionView: View {
    let appState: AppState
    @State private var viewModel: LearningViewModel

    init(appState: AppState) {
        self.appState = appState
        _viewModel = State(initialValue: LearningViewModel(appState: appState))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                BW.bg.ignoresSafeArea()

                Group {
                    if !viewModel.isSessionActive {
                        SessionStartView(
                            currentPhase: viewModel.currentPhase,
                            difficulty: viewModel.currentDifficulty,
                            reviewCount: appState.spacedRepetitionEngine.getWordsNeedingReview(from: appState.progress).count,
                            onStartLearning: { viewModel.startSession() },
                            onStartReview: { viewModel.startReviewSession() }
                        )
                    } else if viewModel.showIntroduction {
                        WordIntroductionView(
                            words: viewModel.introductionWords,
                            onFinish: { viewModel.finishIntroduction() }
                        )
                    } else if viewModel.showSessionSummary {
                        SessionSummaryView(
                            correctCount: viewModel.sessionCorrectCount,
                            totalCount: viewModel.sessionResults.count,
                            totalXP: viewModel.sessionTotalXP,
                            totalTime: viewModel.sessionTotalTime,
                            results: viewModel.sessionResults,
                            onDone: { viewModel.endSession() },
                            onPlayAgain: { viewModel.startSession() }
                        )
                    } else if viewModel.showResult, let result = viewModel.lastResult {
                        QuizResultView(
                            result: result,
                            questionIndex: viewModel.questionIndex,
                            totalQuestions: viewModel.totalQuestions,
                            onNext: { viewModel.advanceOrFinish() },
                            onEnd: { viewModel.endSession() }
                        )
                    } else if let question = viewModel.currentQuestion {
                        VStack(spacing: 0) {
                            SessionProgressBar(
                                current: viewModel.questionIndex + 1,
                                total: viewModel.totalQuestions
                            )
                            SecureView {
                                QuizContentView(question: question, viewModel: viewModel)
                            }
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

// MARK: - Session Progress Bar

private struct SessionProgressBar: View {
    let current: Int
    let total: Int

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("learn.question.progress \(current) \(total)")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(BW.textMuted)
                Spacer()
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(BW.elevated)
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 3)
                        .fill(BW.accentGradient)
                        .frame(width: geo.size.width * CGFloat(current) / CGFloat(total), height: 6)
                        .animation(.easeInOut(duration: 0.3), value: current)
                }
            }
            .frame(height: 6)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
    }
}

// MARK: - Session Summary

private struct SessionSummaryView: View {
    let correctCount: Int
    let totalCount: Int
    let totalXP: Int
    let totalTime: TimeInterval
    let results: [QuizResult]
    let onDone: () -> Void
    let onPlayAgain: () -> Void

    @State private var showContent = false

    private var accuracy: Double {
        guard totalCount > 0 else { return 0 }
        return Double(correctCount) / Double(totalCount) * 100
    }

    private var emoji: String {
        if accuracy == 100 { return "trophy.fill" }
        if accuracy >= 80 { return "star.fill" }
        if accuracy >= 60 { return "hand.thumbsup.fill" }
        return "arrow.clockwise"
    }

    private var emojiColor: Color {
        if accuracy == 100 { return BW.warning }
        if accuracy >= 80 { return BW.success }
        if accuracy >= 60 { return BW.accent }
        return BW.textMuted
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                Spacer(minLength: 20)

                // Icon
                ZStack {
                    Circle()
                        .fill(emojiColor.opacity(0.15))
                        .frame(width: 120, height: 120)
                    Image(systemName: emoji)
                        .font(.system(size: 48))
                        .foregroundStyle(emojiColor)
                }
                .scaleEffect(showContent ? 1.0 : 0.5)
                .opacity(showContent ? 1.0 : 0)

                Text("learn.session.complete")
                    .font(.system(size: 28, weight: .bold, design: .serif))
                    .foregroundStyle(BW.textPrimary)

                // Stats cards
                HStack(spacing: 12) {
                    summaryCard(
                        value: "\(correctCount)/\(totalCount)",
                        label: String(localized: "learn.session.correct"),
                        icon: "checkmark.circle.fill",
                        color: BW.success
                    )
                    summaryCard(
                        value: String(format: "%.0f%%", accuracy),
                        label: String(localized: "learn.session.accuracy"),
                        icon: "target",
                        color: BW.accent
                    )
                }
                .padding(.horizontal, 24)

                HStack(spacing: 12) {
                    summaryCard(
                        value: "+\(totalXP)",
                        label: "XP",
                        icon: "star.fill",
                        color: BW.warning
                    )
                    summaryCard(
                        value: String(format: "%.0fs", totalTime),
                        label: String(localized: "learn.session.time"),
                        icon: "clock.fill",
                        color: BW.accentLight
                    )
                }
                .padding(.horizontal, 24)

                // Per-question breakdown
                VStack(alignment: .leading, spacing: 10) {
                    Text("learn.session.breakdown")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(BW.textMuted)
                        .kerning(0.5)

                    ForEach(Array(results.enumerated()), id: \.offset) { index, result in
                        HStack(spacing: 12) {
                            Text("\(index + 1)")
                                .font(.system(size: 12, weight: .bold).monospacedDigit())
                                .foregroundStyle(BW.textMuted)
                                .frame(width: 20)

                            Image(systemName: result.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(result.isCorrect ? BW.success : .red)

                            Text(quizTypeLabel(result.question.type))
                                .font(.system(size: 14))
                                .foregroundStyle(BW.textSecondary)

                            Spacer()

                            if result.isCorrect {
                                Text("+\(result.xpEarned) XP")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(BW.warning)
                            }

                            Text(String(format: "%.1fs", result.responseTime))
                                .font(.system(size: 12).monospacedDigit())
                                .foregroundStyle(BW.textDim)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(BW.card)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(BW.border, lineWidth: 1)
                        )
                    }
                }
                .padding(.horizontal, 24)

                // Buttons
                VStack(spacing: 12) {
                    Button(action: onPlayAgain) {
                        Text("learn.session.again")
                    }
                    .buttonStyle(BWPrimaryButtonStyle())

                    Button(action: onDone) {
                        Text("learn.session.done")
                            .font(.system(size: 14))
                            .foregroundStyle(BW.textMuted)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 34)
            }
        }
        .background(BW.bg)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                showContent = true
            }
        }
    }

    private func summaryCard(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 22, weight: .bold).monospacedDigit())
                .foregroundStyle(BW.textPrimary)
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(BW.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(BW.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(BW.border, lineWidth: 1)
        )
    }

    private func quizTypeLabel(_ type: QuizType) -> String {
        switch type {
        case .fillInBlank: String(localized: "learn.type.fillblank")
        case .sequenceOrdering: String(localized: "learn.type.sequence")
        case .positionRecall: String(localized: "learn.type.position")
        case .fullTyping: String(localized: "learn.type.typing")
        }
    }
}

// MARK: - Session Start

private struct SessionStartView: View {
    let currentPhase: WordPhase
    let difficulty: DifficultyLevel
    let reviewCount: Int
    let onStartLearning: () -> Void
    let onStartReview: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(BW.accent.opacity(0.15))
                    .frame(width: 120, height: 120)
                Image(systemName: "brain")
                    .font(.system(size: 48))
                    .foregroundStyle(BW.accent)
            }

            VStack(spacing: 8) {
                Text(currentPhase.displayName)
                    .font(.system(size: 24, weight: .bold, design: .serif))
                    .foregroundStyle(BW.textPrimary)
                Text("learn.difficulty \(difficulty.rawValue)")
                    .font(.system(size: 14))
                    .foregroundStyle(BW.textMuted)
                Text("learn.session.count \(LearningViewModel.questionsPerSession)")
                    .font(.system(size: 13))
                    .foregroundStyle(BW.textDim)
            }

            VStack(spacing: 12) {
                Button(action: onStartLearning) {
                    Label(String(localized: "learn.start"), systemImage: "play.fill")
                }
                .buttonStyle(BWPrimaryButtonStyle())

                if reviewCount > 0 {
                    Button(action: onStartReview) {
                        Label(
                            String(localized: "learn.review \(reviewCount)"),
                            systemImage: "arrow.clockwise"
                        )
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(BW.accent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(BW.accent.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .strokeBorder(BW.accent.opacity(0.3), lineWidth: 1)
                        )
                    }
                }
            }
            .padding(.horizontal, 32)

            Spacer()
        }
    }
}

// MARK: - Quiz Content Router

private struct QuizContentView: View {
    let question: QuizQuestion
    @Bindable var viewModel: LearningViewModel

    var body: some View {
        Group {
            switch question.type {
            case .fillInBlank(let positions, let choices):
                FillInBlankView(
                    question: question,
                    blankedPositions: positions,
                    choices: choices,
                    allWords: viewModel.appState.mnemonicWords,
                    displayPositions: viewModel.currentPhase.wordPositions,
                    onSubmit: { viewModel.submitAnswer(answers: $0) }
                )
            case .sequenceOrdering:
                SequenceOrderView(
                    question: question,
                    allWords: viewModel.appState.mnemonicWords,
                    onSubmit: { viewModel.submitAnswer(answers: $0) }
                )
            case .positionRecall(let position):
                PositionRecallView(
                    position: position,
                    onSubmit: { viewModel.submitAnswer(answers: [$0]) }
                )
            case .fullTyping:
                FullTypingView(
                    onSubmit: { viewModel.submitAnswer(answers: $0) }
                )
            }
        }
    }
}
