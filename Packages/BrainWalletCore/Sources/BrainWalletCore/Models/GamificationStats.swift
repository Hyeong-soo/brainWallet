import Foundation

public struct GamificationStats: Codable, Equatable, Sendable {
    public var totalXP: Int
    public var level: Int
    public var currentStreak: Int
    public var longestStreak: Int
    public var unlockedBadges: Set<Badge>
    public var lastActiveDate: Date?

    public init(
        totalXP: Int = 0,
        level: Int = 1,
        currentStreak: Int = 0,
        longestStreak: Int = 0,
        unlockedBadges: Set<Badge> = [],
        lastActiveDate: Date? = nil
    ) {
        self.totalXP = totalXP
        self.level = level
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.unlockedBadges = unlockedBadges
        self.lastActiveDate = lastActiveDate
    }
}
