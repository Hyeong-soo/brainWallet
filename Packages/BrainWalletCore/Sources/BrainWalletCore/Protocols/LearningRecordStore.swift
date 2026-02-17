import Foundation

public protocol LearningRecordStore: Sendable {
    func saveProgress(_ progress: [WordProgress]) throws
    func loadProgress() throws -> [WordProgress]
    func saveQuizResult(_ result: QuizResult) throws
    func loadQuizHistory() throws -> [QuizResult]
    func saveGamificationStats(_ stats: GamificationStats) throws
    func loadGamificationStats() throws -> GamificationStats
}
