import Foundation
import SwiftData
import BrainWalletCore

@Model
final class QuizResultEntity {
    var quizTypeData: Data
    var difficultyRaw: Int
    var targetPositions: [Int]
    var isCorrect: Bool
    var responseTime: TimeInterval
    var xpEarned: Int
    var timestamp: Date

    init(quizTypeData: Data, difficultyRaw: Int, targetPositions: [Int],
         isCorrect: Bool, responseTime: TimeInterval, xpEarned: Int, timestamp: Date) {
        self.quizTypeData = quizTypeData
        self.difficultyRaw = difficultyRaw
        self.targetPositions = targetPositions
        self.isCorrect = isCorrect
        self.responseTime = responseTime
        self.xpEarned = xpEarned
        self.timestamp = timestamp
    }

    convenience init(from result: QuizResult) {
        // Store only quiz metadata — never persist mnemonic words
        // Strip choices from fillInBlank to avoid leaking word data
        let sanitizedType: QuizType = switch result.question.type {
        case .fillInBlank(let positions, _):
            .fillInBlank(blankedPositions: positions, choices: nil)
        default:
            result.question.type
        }
        let typeData = (try? JSONEncoder().encode(sanitizedType)) ?? Data()
        self.init(
            quizTypeData: typeData,
            difficultyRaw: result.question.difficulty.rawValue,
            targetPositions: result.question.targetPositions,
            isCorrect: result.isCorrect,
            responseTime: result.responseTime,
            xpEarned: result.xpEarned,
            timestamp: result.timestamp
        )
    }

    func toQuizResult() -> QuizResult? {
        guard let quizType = try? JSONDecoder().decode(QuizType.self, from: quizTypeData),
              let difficulty = DifficultyLevel(rawValue: difficultyRaw)
        else { return nil }

        let question = QuizQuestion(
            type: quizType,
            difficulty: difficulty,
            targetPositions: targetPositions,
            correctAnswers: [],
            timestamp: timestamp
        )

        return QuizResult(
            question: question,
            userAnswers: [],
            isCorrect: isCorrect,
            responseTime: responseTime,
            xpEarned: xpEarned,
            timestamp: timestamp
        )
    }
}
