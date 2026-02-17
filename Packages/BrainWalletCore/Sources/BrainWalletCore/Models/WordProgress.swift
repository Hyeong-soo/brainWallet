import Foundation

public struct WordProgress: Codable, Equatable, Sendable {
    public var wordPosition: Int
    public var state: LearningState
    public var nextReviewDate: Date?
    public var correctCount: Int
    public var incorrectCount: Int
    public var lastReviewedAt: Date?

    public init(
        wordPosition: Int,
        state: LearningState = .new,
        nextReviewDate: Date? = nil,
        correctCount: Int = 0,
        incorrectCount: Int = 0,
        lastReviewedAt: Date? = nil
    ) {
        self.wordPosition = wordPosition
        self.state = state
        self.nextReviewDate = nextReviewDate
        self.correctCount = correctCount
        self.incorrectCount = incorrectCount
        self.lastReviewedAt = lastReviewedAt
    }

    public var accuracy: Double {
        let total = correctCount + incorrectCount
        guard total > 0 else { return 0 }
        return Double(correctCount) / Double(total)
    }
}
