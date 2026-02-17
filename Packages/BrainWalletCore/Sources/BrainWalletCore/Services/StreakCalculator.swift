import Foundation

public struct StreakCalculator: Sendable {
    private let dateProvider: DateProviding
    private let calendar: Calendar

    public init(
        dateProvider: DateProviding = SystemDateProvider(),
        calendar: Calendar = .current
    ) {
        self.dateProvider = dateProvider
        self.calendar = calendar
    }

    /// Calculate streak info based on last active date and session dates.
    public func calculateStreak(
        lastActiveDate: Date?,
        today: Date? = nil
    ) -> StreakInfo {
        let currentDate = today ?? dateProvider.now

        guard let lastActive = lastActiveDate else {
            return StreakInfo(current: 0, isActiveToday: false)
        }

        let isToday = calendar.isDate(lastActive, inSameDayAs: currentDate)
        let isYesterday = calendar.isDate(
            lastActive,
            inSameDayAs: calendar.date(byAdding: .day, value: -1, to: currentDate)!
        )

        if isToday {
            return StreakInfo(current: 1, isActiveToday: true)
        } else if isYesterday {
            return StreakInfo(current: 1, isActiveToday: false)
        } else {
            // Gap > 1 day: streak broken
            return StreakInfo(current: 0, isActiveToday: false)
        }
    }

    /// Update streak with a new activity.
    public func updateStreak(
        currentStreak: Int,
        lastActiveDate: Date?,
        longestStreak: Int
    ) -> (newStreak: Int, newLongestStreak: Int, lastActiveDate: Date) {
        let now = dateProvider.now

        guard let lastActive = lastActiveDate else {
            // First ever activity
            return (newStreak: 1, newLongestStreak: max(longestStreak, 1), lastActiveDate: now)
        }

        let isToday = calendar.isDate(lastActive, inSameDayAs: now)
        if isToday {
            // Already active today, no change
            return (newStreak: currentStreak, newLongestStreak: longestStreak, lastActiveDate: now)
        }

        let isYesterday = calendar.isDate(
            lastActive,
            inSameDayAs: calendar.date(byAdding: .day, value: -1, to: now)!
        )

        if isYesterday {
            let newStreak = currentStreak + 1
            return (
                newStreak: newStreak,
                newLongestStreak: max(longestStreak, newStreak),
                lastActiveDate: now
            )
        } else {
            // Streak broken
            return (newStreak: 1, newLongestStreak: longestStreak, lastActiveDate: now)
        }
    }
}

public struct StreakInfo: Equatable, Sendable {
    public let current: Int
    public let isActiveToday: Bool

    public init(current: Int, isActiveToday: Bool) {
        self.current = current
        self.isActiveToday = isActiveToday
    }
}
