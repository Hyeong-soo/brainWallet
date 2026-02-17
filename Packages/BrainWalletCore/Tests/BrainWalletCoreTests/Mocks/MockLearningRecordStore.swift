import Foundation
@testable import BrainWalletCore

final class MockLearningRecordStore: LearningRecordStore, @unchecked Sendable {
    var progressStore: [WordProgress] = []
    var quizHistory: [QuizResult] = []
    var gamificationStats: GamificationStats = GamificationStats()

    func saveProgress(_ progress: [WordProgress]) throws {
        progressStore = progress
    }

    func loadProgress() throws -> [WordProgress] {
        progressStore
    }

    func saveQuizResult(_ result: QuizResult) throws {
        quizHistory.append(result)
    }

    func loadQuizHistory() throws -> [QuizResult] {
        quizHistory
    }

    func saveGamificationStats(_ stats: GamificationStats) throws {
        gamificationStats = stats
    }

    func loadGamificationStats() throws -> GamificationStats {
        gamificationStats
    }
}
