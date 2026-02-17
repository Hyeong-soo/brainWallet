import Foundation

public enum LearningState: Codable, Equatable, Sendable {
    case new
    case learning(currentInterval: ReviewInterval)
    case reviewing
    case mastered
}
