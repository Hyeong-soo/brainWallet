import Foundation
import SwiftData
import BrainWalletCore

@Model
final class QuizResultEntity {
    var questionData: Data
    var userAnswersData: Data
    var isCorrect: Bool
    var responseTime: TimeInterval
    var xpEarned: Int
    var timestamp: Date

    init(questionData: Data, userAnswersData: Data, isCorrect: Bool,
         responseTime: TimeInterval, xpEarned: Int, timestamp: Date) {
        self.questionData = questionData
        self.userAnswersData = userAnswersData
        self.isCorrect = isCorrect
        self.responseTime = responseTime
        self.xpEarned = xpEarned
        self.timestamp = timestamp
    }

    convenience init(from result: QuizResult) {
        let questionData = (try? JSONEncoder().encode(result.question)) ?? Data()
        let answersData = (try? JSONEncoder().encode(result.userAnswers)) ?? Data()
        self.init(
            questionData: questionData,
            userAnswersData: answersData,
            isCorrect: result.isCorrect,
            responseTime: result.responseTime,
            xpEarned: result.xpEarned,
            timestamp: result.timestamp
        )
    }

    func toQuizResult() -> QuizResult? {
        guard let question = try? JSONDecoder().decode(QuizQuestion.self, from: questionData),
              let answers = try? JSONDecoder().decode([String].self, from: userAnswersData)
        else { return nil }

        return QuizResult(
            question: question,
            userAnswers: answers,
            isCorrect: isCorrect,
            responseTime: responseTime,
            xpEarned: xpEarned,
            timestamp: timestamp
        )
    }
}
