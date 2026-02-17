import Foundation
import SwiftData
import BrainWalletCore

@Model
final class WordProgressEntity {
    @Attribute(.unique) var wordPosition: Int
    var stateData: Data
    var nextReviewDate: Date?
    var correctCount: Int
    var incorrectCount: Int
    var lastReviewedAt: Date?

    init(wordPosition: Int, stateData: Data, nextReviewDate: Date? = nil,
         correctCount: Int = 0, incorrectCount: Int = 0, lastReviewedAt: Date? = nil) {
        self.wordPosition = wordPosition
        self.stateData = stateData
        self.nextReviewDate = nextReviewDate
        self.correctCount = correctCount
        self.incorrectCount = incorrectCount
        self.lastReviewedAt = lastReviewedAt
    }

    convenience init(from progress: WordProgress) {
        let stateData = (try? JSONEncoder().encode(progress.state)) ?? Data()
        self.init(
            wordPosition: progress.wordPosition,
            stateData: stateData,
            nextReviewDate: progress.nextReviewDate,
            correctCount: progress.correctCount,
            incorrectCount: progress.incorrectCount,
            lastReviewedAt: progress.lastReviewedAt
        )
    }

    func toWordProgress() -> WordProgress {
        let state = (try? JSONDecoder().decode(LearningState.self, from: stateData)) ?? .new
        return WordProgress(
            wordPosition: wordPosition,
            state: state,
            nextReviewDate: nextReviewDate,
            correctCount: correctCount,
            incorrectCount: incorrectCount,
            lastReviewedAt: lastReviewedAt
        )
    }
}
