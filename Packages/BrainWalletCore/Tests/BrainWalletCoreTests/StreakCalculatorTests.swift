import Testing
import Foundation
@testable import BrainWalletCore

@Suite("StreakCalculator Tests")
struct StreakCalculatorTests {
    let dateProvider = MockDateProvider()
    var calculator: StreakCalculator

    init() {
        calculator = StreakCalculator(dateProvider: dateProvider)
    }

    // MARK: - Calculate Streak

    @Test("No last active date returns 0 streak")
    func noLastActive() {
        let info = calculator.calculateStreak(lastActiveDate: nil)
        #expect(info.current == 0)
        #expect(!info.isActiveToday)
    }

    @Test("Active today returns streak 1 and isActiveToday true")
    func activeToday() {
        let info = calculator.calculateStreak(lastActiveDate: dateProvider.now)
        #expect(info.current == 1)
        #expect(info.isActiveToday)
    }

    @Test("Active yesterday returns streak 1 but isActiveToday false")
    func activeYesterday() {
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: dateProvider.now)!
        let info = calculator.calculateStreak(lastActiveDate: yesterday)
        #expect(info.current == 1)
        #expect(!info.isActiveToday)
    }

    @Test("Gap of 2 days resets streak to 0")
    func gapResets() {
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: dateProvider.now)!
        let info = calculator.calculateStreak(lastActiveDate: twoDaysAgo)
        #expect(info.current == 0)
        #expect(!info.isActiveToday)
    }

    // MARK: - Update Streak

    @Test("First activity starts streak at 1")
    func firstActivity() {
        let result = calculator.updateStreak(
            currentStreak: 0,
            lastActiveDate: nil,
            longestStreak: 0
        )
        #expect(result.newStreak == 1)
        #expect(result.newLongestStreak == 1)
    }

    @Test("Same day activity does not increment streak")
    func sameDayNoIncrement() {
        let result = calculator.updateStreak(
            currentStreak: 3,
            lastActiveDate: dateProvider.now,
            longestStreak: 5
        )
        #expect(result.newStreak == 3)
        #expect(result.newLongestStreak == 5)
    }

    @Test("Consecutive day increments streak")
    func consecutiveDayIncrements() {
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: dateProvider.now)!
        let result = calculator.updateStreak(
            currentStreak: 3,
            lastActiveDate: yesterday,
            longestStreak: 5
        )
        #expect(result.newStreak == 4)
        #expect(result.newLongestStreak == 5)
    }

    @Test("Consecutive day updates longest streak when exceeded")
    func longestStreakUpdated() {
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: dateProvider.now)!
        let result = calculator.updateStreak(
            currentStreak: 5,
            lastActiveDate: yesterday,
            longestStreak: 5
        )
        #expect(result.newStreak == 6)
        #expect(result.newLongestStreak == 6)
    }

    @Test("Gap of 2+ days resets streak to 1")
    func gapResetsStreak() {
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: dateProvider.now)!
        let result = calculator.updateStreak(
            currentStreak: 10,
            lastActiveDate: twoDaysAgo,
            longestStreak: 10
        )
        #expect(result.newStreak == 1)
        #expect(result.newLongestStreak == 10)
    }
}
