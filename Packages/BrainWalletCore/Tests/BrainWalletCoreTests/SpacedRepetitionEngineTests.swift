import Testing
import Foundation
@testable import BrainWalletCore

@Suite("SpacedRepetitionEngine Tests")
struct SpacedRepetitionEngineTests {
    let dateProvider = MockDateProvider()
    var engine: SpacedRepetitionEngine

    init() {
        engine = SpacedRepetitionEngine(dateProvider: dateProvider)
    }

    // MARK: - Correct Answer Progression

    @Test("Correct answer on new word starts learning at 20min interval")
    func correctOnNew() {
        let progress = WordProgress(wordPosition: 0)
        let result = engine.processAnswer(progress: progress, isCorrect: true)

        #expect(result.state == .learning(currentInterval: .minutes20))
        #expect(result.correctCount == 1)
        #expect(result.nextReviewDate != nil)
    }

    @Test("Correct answers advance through all 7 intervals in sequence")
    func correctAdvancesThroughAllIntervals() {
        var progress = WordProgress(wordPosition: 0)

        // New → learning(.minutes20)
        progress = engine.processAnswer(progress: progress, isCorrect: true)
        #expect(progress.state == .learning(currentInterval: .minutes20))

        // .minutes20 → .hour1
        dateProvider.advance(by: ReviewInterval.minutes20.timeInterval)
        progress = engine.processAnswer(progress: progress, isCorrect: true)
        #expect(progress.state == .learning(currentInterval: .hour1))

        // .hour1 → .day1
        dateProvider.advance(by: ReviewInterval.hour1.timeInterval)
        progress = engine.processAnswer(progress: progress, isCorrect: true)
        #expect(progress.state == .learning(currentInterval: .day1))

        // .day1 → .days3
        dateProvider.advance(by: ReviewInterval.day1.timeInterval)
        progress = engine.processAnswer(progress: progress, isCorrect: true)
        #expect(progress.state == .learning(currentInterval: .days3))

        // .days3 → .week1
        dateProvider.advance(by: ReviewInterval.days3.timeInterval)
        progress = engine.processAnswer(progress: progress, isCorrect: true)
        #expect(progress.state == .learning(currentInterval: .week1))

        // .week1 → .weeks2
        dateProvider.advance(by: ReviewInterval.week1.timeInterval)
        progress = engine.processAnswer(progress: progress, isCorrect: true)
        #expect(progress.state == .learning(currentInterval: .weeks2))

        // .weeks2 → .month1
        dateProvider.advance(by: ReviewInterval.weeks2.timeInterval)
        progress = engine.processAnswer(progress: progress, isCorrect: true)
        #expect(progress.state == .learning(currentInterval: .month1))

        // .month1 → mastered
        dateProvider.advance(by: ReviewInterval.month1.timeInterval)
        progress = engine.processAnswer(progress: progress, isCorrect: true)
        #expect(progress.state == .mastered)
        #expect(progress.nextReviewDate == nil)
    }

    // MARK: - Wrong Answer Reset

    @Test("Wrong answer resets interval to minutes20")
    func wrongAnswerResets() {
        var progress = WordProgress(wordPosition: 0)

        // Advance to day1
        progress = engine.processAnswer(progress: progress, isCorrect: true)
        dateProvider.advance(by: ReviewInterval.minutes20.timeInterval)
        progress = engine.processAnswer(progress: progress, isCorrect: true)
        dateProvider.advance(by: ReviewInterval.hour1.timeInterval)
        progress = engine.processAnswer(progress: progress, isCorrect: true)
        #expect(progress.state == .learning(currentInterval: .day1))

        // Wrong answer → reset
        dateProvider.advance(by: ReviewInterval.day1.timeInterval)
        progress = engine.processAnswer(progress: progress, isCorrect: false)
        #expect(progress.state == .learning(currentInterval: .minutes20))
        #expect(progress.incorrectCount == 1)
    }

    @Test("Wrong answer on new word starts at minutes20")
    func wrongOnNew() {
        let progress = WordProgress(wordPosition: 0)
        let result = engine.processAnswer(progress: progress, isCorrect: false)
        #expect(result.state == .learning(currentInterval: .minutes20))
        #expect(result.incorrectCount == 1)
        #expect(result.correctCount == 0)
    }

    // MARK: - Review Filtering

    @Test("getWordsNeedingReview returns words past their review date")
    func wordsNeedingReview() {
        let now = dateProvider.now
        let progress = [
            WordProgress(
                wordPosition: 0,
                state: .learning(currentInterval: .minutes20),
                nextReviewDate: now.addingTimeInterval(-60) // 1 min overdue
            ),
            WordProgress(
                wordPosition: 1,
                state: .learning(currentInterval: .hour1),
                nextReviewDate: now.addingTimeInterval(3600) // 1 hour in future
            ),
            WordProgress(
                wordPosition: 2,
                state: .new
            ),
        ]

        let needReview = engine.getWordsNeedingReview(from: progress)
        #expect(needReview.count == 1)
        #expect(needReview[0].wordPosition == 0)
    }

    @Test("Word reviewed exactly at nextReviewDate is included")
    func reviewAtBoundary() {
        let now = dateProvider.now
        let progress = [
            WordProgress(
                wordPosition: 0,
                state: .learning(currentInterval: .minutes20),
                nextReviewDate: now // exactly now
            ),
        ]

        let needReview = engine.getWordsNeedingReview(from: progress)
        #expect(needReview.count == 1)
    }

    @Test("Mastered words with no review date are excluded")
    func masteredExcluded() {
        let progress = [
            WordProgress(wordPosition: 0, state: .mastered),
        ]

        let needReview = engine.getWordsNeedingReview(from: progress)
        #expect(needReview.isEmpty)
    }

    // MARK: - Count Tracking

    @Test("Correct and incorrect counts accumulate properly")
    func countTracking() {
        var progress = WordProgress(wordPosition: 0)

        progress = engine.processAnswer(progress: progress, isCorrect: true)
        progress = engine.processAnswer(progress: progress, isCorrect: true)
        progress = engine.processAnswer(progress: progress, isCorrect: false)
        progress = engine.processAnswer(progress: progress, isCorrect: true)

        #expect(progress.correctCount == 3)
        #expect(progress.incorrectCount == 1)
    }

    @Test("lastReviewedAt is updated on each answer")
    func lastReviewedAt() {
        let progress = WordProgress(wordPosition: 0)

        let before = dateProvider.now
        let result = engine.processAnswer(progress: progress, isCorrect: true)
        #expect(result.lastReviewedAt == before)

        dateProvider.advance(by: 100)
        let result2 = engine.processAnswer(progress: result, isCorrect: true)
        #expect(result2.lastReviewedAt == dateProvider.now)
    }

    // MARK: - Initialize

    @Test("initializeProgress creates 12 new word progresses")
    func initializeProgress() {
        let progress = engine.initializeProgress()
        #expect(progress.count == 12)
        for (i, p) in progress.enumerated() {
            #expect(p.wordPosition == i)
            #expect(p.state == .new)
        }
    }
}
