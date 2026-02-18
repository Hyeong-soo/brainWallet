import SwiftUI
import BrainWalletCore

@MainActor
@Observable
final class LearningViewModel {
    let appState: AppState

    // Session config
    static let questionsPerSession = 5

    // Current state
    var currentQuestion: QuizQuestion?
    var userAnswers: [String] = []
    var showResult = false
    var lastResult: QuizResult?
    var sessionStartTime: Date = Date()
    var isSessionActive = false

    // Session tracking
    var questionIndex = 0
    var totalQuestions = questionsPerSession
    var sessionResults: [QuizResult] = []
    var showSessionSummary = false
    var isReviewSession = false

    // Word introduction
    var showIntroduction = false
    var introductionWords: [MnemonicWord] = []

    init(appState: AppState) {
        self.appState = appState
    }

    var currentPhase: WordPhase {
        appState.phaseManager.currentPhase(from: appState.progress)
    }

    var currentDifficulty: DifficultyLevel {
        appState.difficultyManager.currentDifficulty(for: currentPhase, progress: appState.progress)
    }

    var sessionCorrectCount: Int {
        sessionResults.filter(\.isCorrect).count
    }

    var sessionTotalXP: Int {
        sessionResults.reduce(0) { $0 + $1.xpEarned }
    }

    var sessionTotalTime: TimeInterval {
        sessionResults.reduce(0) { $0 + $1.responseTime }
    }

    func startSession() {
        guard !appState.mnemonicWords.isEmpty else { return }
        isReviewSession = false
        totalQuestions = Self.questionsPerSession
        resetSession()
        isSessionActive = true

        if shouldShowIntroduction() {
            let positions = currentPhase.wordPositions
            introductionWords = appState.mnemonicWords.filter { positions.contains($0.position) }
                .sorted { $0.position < $1.position }
            showIntroduction = true
        } else {
            generateNextQuestion()
        }
    }

    func finishIntroduction() {
        showIntroduction = false
        introductionWords = []
        generateNextQuestion()
    }

    private func shouldShowIntroduction() -> Bool {
        guard currentPhase != .integration else { return false }
        let positions = currentPhase.wordPositions
        return positions.allSatisfy { pos in
            appState.progress.first(where: { $0.wordPosition == pos })?.state == .new
        }
    }

    func startReviewSession() {
        guard !appState.mnemonicWords.isEmpty else { return }
        let wordsNeedingReview = appState.spacedRepetitionEngine.getWordsNeedingReview(from: appState.progress)
        guard !wordsNeedingReview.isEmpty else { return }

        isReviewSession = true
        totalQuestions = min(wordsNeedingReview.count, Self.questionsPerSession)
        resetSession()
        isSessionActive = true
        generateReviewQuestion()
    }

    func generateNextQuestion() {
        if isReviewSession {
            generateReviewQuestion()
        } else {
            currentQuestion = appState.quizGenerator.generateQuiz(
                for: currentPhase,
                difficulty: currentDifficulty,
                allWords: appState.mnemonicWords
            )
        }
        sessionStartTime = Date()
        userAnswers = []
        showResult = false
    }

    private func generateReviewQuestion() {
        let wordsNeedingReview = appState.spacedRepetitionEngine.getWordsNeedingReview(from: appState.progress)
        let positions = wordsNeedingReview.map(\.wordPosition)
        let reviewWords = appState.mnemonicWords.filter { positions.contains($0.position) }
        guard let word = reviewWords.randomElement() else {
            finishSession()
            return
        }

        currentQuestion = QuizQuestion(
            type: .positionRecall(position: word.position),
            difficulty: .level5,
            targetPositions: [word.position],
            correctAnswers: [word.word],
            timestamp: Date()
        )
        sessionStartTime = Date()
        userAnswers = []
        showResult = false
    }

    func advanceOrFinish() {
        questionIndex += 1
        if questionIndex >= totalQuestions {
            finishSession()
        } else {
            generateNextQuestion()
        }
    }

    func submitAnswer(answers: [String]) {
        guard let question = currentQuestion else { return }

        let responseTime = Date().timeIntervalSince(sessionStartTime)
        let normalizedAnswers = answers.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }

        let isCorrect: Bool
        switch question.type {
        case .fillInBlank:
            isCorrect = normalizedAnswers == question.correctAnswers.map { $0.lowercased() }
        case .sequenceOrdering:
            isCorrect = normalizedAnswers == question.correctAnswers.map { $0.lowercased() }
        case .positionRecall:
            isCorrect = normalizedAnswers.first?.lowercased() == question.correctAnswers.first?.lowercased()
        case .fullTyping:
            isCorrect = normalizedAnswers == question.correctAnswers.map { $0.lowercased() }
        }

        let xp = isCorrect ? appState.gamificationEngine.calculateXP(for: QuizResult(
            question: question, userAnswers: normalizedAnswers,
            isCorrect: true, responseTime: responseTime, xpEarned: 0, timestamp: Date()
        )) : 0

        let result = QuizResult(
            question: question,
            userAnswers: normalizedAnswers,
            isCorrect: isCorrect,
            responseTime: responseTime,
            xpEarned: xp,
            timestamp: Date()
        )

        lastResult = result
        sessionResults.append(result)

        if isCorrect {
            HapticFeedback.success()
        } else {
            HapticFeedback.error()
        }

        // Update progress for each target word
        for position in question.targetPositions {
            if let index = appState.progress.firstIndex(where: { $0.wordPosition == position }) {
                appState.progress[index] = appState.spacedRepetitionEngine.processAnswer(
                    progress: appState.progress[index],
                    isCorrect: isCorrect
                )
            }
        }

        // Update gamification
        appState.gamificationStats.totalXP += xp
        appState.gamificationStats.level = appState.gamificationEngine.calculateLevel(
            from: appState.gamificationStats.totalXP
        )
        let streakResult = appState.streakCalculator.updateStreak(
            currentStreak: appState.gamificationStats.currentStreak,
            lastActiveDate: appState.gamificationStats.lastActiveDate,
            longestStreak: appState.gamificationStats.longestStreak
        )
        appState.gamificationStats.currentStreak = streakResult.newStreak
        appState.gamificationStats.longestStreak = streakResult.newLongestStreak
        appState.gamificationStats.lastActiveDate = streakResult.lastActiveDate

        // Save quiz result to SwiftData
        appState.saveQuizResult(result)

        // Check badges with full history
        let quizHistory = appState.loadQuizHistory()
        let newBadges = appState.gamificationEngine.checkBadgeUnlocks(
            stats: appState.gamificationStats,
            progress: appState.progress,
            quizHistory: quizHistory
        )
        appState.gamificationStats.unlockedBadges.formUnion(newBadges)

        // Save state
        appState.saveProgress(appState.progress)
        appState.saveGamificationStats()

        // Schedule review notifications
        appState.scheduleNotifications()

        showResult = true
    }

    func endSession() {
        isSessionActive = false
        currentQuestion = nil
        showResult = false
        showSessionSummary = false
    }

    private func finishSession() {
        showResult = false
        currentQuestion = nil
        showSessionSummary = true
        HapticFeedback.success()
    }

    private func resetSession() {
        questionIndex = 0
        sessionResults = []
        showResult = false
        showSessionSummary = false
        showIntroduction = false
        introductionWords = []
        currentQuestion = nil
        lastResult = nil
    }
}
