import Foundation

public struct QuizResult: Codable, Equatable, Sendable {
    public let question: QuizQuestion
    public let userAnswers: [String]
    public let isCorrect: Bool
    public let responseTime: TimeInterval
    public let xpEarned: Int
    public let timestamp: Date

    public init(
        question: QuizQuestion,
        userAnswers: [String],
        isCorrect: Bool,
        responseTime: TimeInterval,
        xpEarned: Int,
        timestamp: Date
    ) {
        self.question = question
        self.userAnswers = userAnswers
        self.isCorrect = isCorrect
        self.responseTime = responseTime
        self.xpEarned = xpEarned
        self.timestamp = timestamp
    }
}
