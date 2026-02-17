import Testing
import Foundation
@testable import BrainWalletCore

@Suite("GamificationEngine Tests")
struct GamificationEngineTests {
    let engine = GamificationEngine()

    // MARK: - XP Calculation

    @Test("Correct answer earns base XP based on difficulty")
    func correctEarnsXP() {
        let question = QuizQuestion(
            type: .fillInBlank(blankedPositions: [0], choices: ["a", "b"]),
            difficulty: .level3,
            targetPositions: [0],
            correctAnswers: ["abandon"],
            timestamp: Date()
        )
        let result = QuizResult(
            question: question,
            userAnswers: ["abandon"],
            isCorrect: true,
            responseTime: 10.0,
            xpEarned: 0,
            timestamp: Date()
        )
        let xp = engine.calculateXP(for: result)
        #expect(xp == 30) // level3 baseXP = 30
    }

    @Test("Wrong answer earns 0 XP")
    func wrongEarnsNoXP() {
        let question = QuizQuestion(
            type: .fillInBlank(blankedPositions: [0], choices: nil),
            difficulty: .level1,
            targetPositions: [0],
            correctAnswers: ["abandon"],
            timestamp: Date()
        )
        let result = QuizResult(
            question: question,
            userAnswers: ["wrong"],
            isCorrect: false,
            responseTime: 10.0,
            xpEarned: 0,
            timestamp: Date()
        )
        #expect(engine.calculateXP(for: result) == 0)
    }

    @Test("Fast answer gets speed bonus")
    func speedBonus() {
        let question = QuizQuestion(
            type: .fillInBlank(blankedPositions: [0], choices: nil),
            difficulty: .level2,
            targetPositions: [0],
            correctAnswers: ["abandon"],
            timestamp: Date()
        )
        let fastResult = QuizResult(
            question: question,
            userAnswers: ["abandon"],
            isCorrect: true,
            responseTime: 3.0,
            xpEarned: 0,
            timestamp: Date()
        )
        let slowResult = QuizResult(
            question: question,
            userAnswers: ["abandon"],
            isCorrect: true,
            responseTime: 10.0,
            xpEarned: 0,
            timestamp: Date()
        )
        let fastXP = engine.calculateXP(for: fastResult)
        let slowXP = engine.calculateXP(for: slowResult)
        #expect(fastXP > slowXP)
    }

    // MARK: - Level Calculation

    @Test("0 XP is level 1")
    func level1AtZero() {
        #expect(engine.calculateLevel(from: 0) == 1)
    }

    @Test("100 XP is level 2")
    func level2() {
        #expect(engine.calculateLevel(from: 100) == 2)
    }

    @Test("299 XP is still level 2")
    func level2Boundary() {
        #expect(engine.calculateLevel(from: 299) == 2)
    }

    @Test("300 XP is level 3")
    func level3() {
        #expect(engine.calculateLevel(from: 300) == 3)
    }

    // MARK: - Badge Unlocks

    @Test("First Step badge unlocks after first quiz")
    func firstStepBadge() {
        let stats = GamificationStats()
        let progress = (0..<12).map { WordProgress(wordPosition: $0) }
        let quizHistory = [makeQuizResult(isCorrect: true)]
        let newBadges = engine.checkBadgeUnlocks(stats: stats, progress: progress, quizHistory: quizHistory)
        #expect(newBadges.contains(.firstStep))
    }

    @Test("Phase Clear badge when words 0-2 mastered")
    func phaseClearBadge() {
        let stats = GamificationStats()
        var progress = (0..<12).map { WordProgress(wordPosition: $0) }
        for i in 0...2 { progress[i].state = .mastered }
        let quizHistory = [makeQuizResult(isCorrect: true)]
        let newBadges = engine.checkBadgeUnlocks(stats: stats, progress: progress, quizHistory: quizHistory)
        #expect(newBadges.contains(.phaseClear))
    }

    @Test("Brain Wallet badge when all 12 mastered")
    func brainWalletBadge() {
        let stats = GamificationStats()
        var progress = (0..<12).map { WordProgress(wordPosition: $0) }
        for i in 0...11 { progress[i].state = .mastered }
        let quizHistory = [makeQuizResult(isCorrect: true)]
        let newBadges = engine.checkBadgeUnlocks(stats: stats, progress: progress, quizHistory: quizHistory)
        #expect(newBadges.contains(.brainWallet))
    }

    @Test("Already unlocked badges are not returned again")
    func noDuplicateBadges() {
        var stats = GamificationStats()
        stats.unlockedBadges.insert(.firstStep)
        let progress = (0..<12).map { WordProgress(wordPosition: $0) }
        let quizHistory = [makeQuizResult(isCorrect: true)]
        let newBadges = engine.checkBadgeUnlocks(stats: stats, progress: progress, quizHistory: quizHistory)
        #expect(!newBadges.contains(.firstStep))
    }

    @Test("7-day streak badge")
    func streak7Badge() {
        var stats = GamificationStats()
        stats.currentStreak = 7
        let progress = (0..<12).map { WordProgress(wordPosition: $0) }
        let newBadges = engine.checkBadgeUnlocks(stats: stats, progress: progress, quizHistory: [])
        #expect(newBadges.contains(.streak7Day))
    }

    // MARK: - Helpers

    private func makeQuizResult(isCorrect: Bool, type: QuizType = .fullTyping) -> QuizResult {
        let question = QuizQuestion(
            type: type,
            difficulty: .level7,
            targetPositions: Array(0...11),
            correctAnswers: (0..<12).map { "word\($0)" },
            timestamp: Date()
        )
        return QuizResult(
            question: question,
            userAnswers: (0..<12).map { "word\($0)" },
            isCorrect: isCorrect,
            responseTime: 10.0,
            xpEarned: 0,
            timestamp: Date()
        )
    }
}
