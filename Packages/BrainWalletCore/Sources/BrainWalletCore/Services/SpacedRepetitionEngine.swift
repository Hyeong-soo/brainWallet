import Foundation

public struct SpacedRepetitionEngine: Sendable {
    private let dateProvider: DateProviding

    public init(dateProvider: DateProviding = SystemDateProvider()) {
        self.dateProvider = dateProvider
    }

    /// Process an answer and return updated progress.
    /// Correct → advance to next interval. Wrong → reset to .minutes20.
    public func processAnswer(
        progress: WordProgress,
        isCorrect: Bool
    ) -> WordProgress {
        var updated = progress
        let now = dateProvider.now
        updated.lastReviewedAt = now

        if isCorrect {
            updated.correctCount += 1

            switch progress.state {
            case .new:
                updated.state = .learning(currentInterval: .minutes20)
                updated.nextReviewDate = now.addingTimeInterval(ReviewInterval.minutes20.timeInterval)

            case .learning(let currentInterval):
                if let nextInterval = currentInterval.next {
                    updated.state = .learning(currentInterval: nextInterval)
                    updated.nextReviewDate = now.addingTimeInterval(nextInterval.timeInterval)
                } else {
                    // Completed all intervals → mastered
                    updated.state = .mastered
                    updated.nextReviewDate = nil
                }

            case .reviewing:
                updated.state = .mastered
                updated.nextReviewDate = nil

            case .mastered:
                // Already mastered, no change
                break
            }
        } else {
            updated.incorrectCount += 1
            // Reset to first interval
            updated.state = .learning(currentInterval: .minutes20)
            updated.nextReviewDate = now.addingTimeInterval(ReviewInterval.minutes20.timeInterval)
        }

        return updated
    }

    /// Returns words that need review (nextReviewDate <= now).
    public func getWordsNeedingReview(from progress: [WordProgress]) -> [WordProgress] {
        let now = dateProvider.now
        return progress.filter { wordProgress in
            guard let nextReview = wordProgress.nextReviewDate else { return false }
            return nextReview <= now
        }
    }

    /// Calculate next review date for a given interval from a given date.
    public func calculateNextReviewDate(
        for interval: ReviewInterval,
        from date: Date
    ) -> Date {
        date.addingTimeInterval(interval.timeInterval)
    }

    /// Initialize progress for all 12 words.
    public func initializeProgress() -> [WordProgress] {
        (0..<12).map { WordProgress(wordPosition: $0) }
    }
}
