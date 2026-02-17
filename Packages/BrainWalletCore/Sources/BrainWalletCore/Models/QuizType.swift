import Foundation

public enum QuizType: Codable, Equatable, Sendable {
    case fillInBlank(blankedPositions: [Int], choices: [String]?)
    case sequenceOrdering(wordCount: Int)
    case positionRecall(position: Int)
    case fullTyping
}
