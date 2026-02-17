import Foundation

public struct QuizQuestion: Codable, Equatable, Sendable {
    public let type: QuizType
    public let difficulty: DifficultyLevel
    public let targetPositions: [Int]
    public let correctAnswers: [String]
    public let timestamp: Date

    public init(
        type: QuizType,
        difficulty: DifficultyLevel,
        targetPositions: [Int],
        correctAnswers: [String],
        timestamp: Date
    ) {
        self.type = type
        self.difficulty = difficulty
        self.targetPositions = targetPositions
        self.correctAnswers = correctAnswers
        self.timestamp = timestamp
    }
}
