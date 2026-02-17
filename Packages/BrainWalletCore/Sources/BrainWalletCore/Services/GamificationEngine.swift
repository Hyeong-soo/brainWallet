import Foundation

public struct GamificationEngine: Sendable {
    /// XP thresholds per level.
    /// Level 1: 0, Level 2: 100, Level 3: 300, Level 4: 600, Level 5: 1000, ...
    private static let levelThresholds: [Int] = [
        0, 100, 300, 600, 1000, 1500, 2100, 2800, 3600, 4500, 5500,
    ]

    public init() {}

    /// Calculate XP earned for a quiz result.
    public func calculateXP(for result: QuizResult) -> Int {
        guard result.isCorrect else { return 0 }

        let baseXP = result.question.difficulty.baseXP

        // Speed bonus: if answered within 5 seconds, +50% XP
        let speedBonus: Double = result.responseTime < 5.0 ? 1.5 : 1.0

        return Int(Double(baseXP) * speedBonus)
    }

    /// Calculate level from total XP.
    public func calculateLevel(from totalXP: Int) -> Int {
        for (level, threshold) in Self.levelThresholds.enumerated().reversed() {
            if totalXP >= threshold {
                return level + 1
            }
        }
        return 1
    }

    /// XP needed for next level.
    public func xpForNextLevel(currentXP: Int) -> (needed: Int, total: Int)? {
        let currentLevel = calculateLevel(from: currentXP)
        guard currentLevel < Self.levelThresholds.count else { return nil }
        let nextThreshold = Self.levelThresholds[currentLevel]
        return (needed: nextThreshold - currentXP, total: nextThreshold)
    }

    /// Check which badges should be unlocked based on current state.
    public func checkBadgeUnlocks(
        stats: GamificationStats,
        progress: [WordProgress],
        quizHistory: [QuizResult]
    ) -> Set<Badge> {
        var newBadges = Set<Badge>()

        // First Step: any quiz completed
        if !quizHistory.isEmpty {
            newBadges.insert(.firstStep)
        }

        let masteredCount = progress.filter { $0.state == .mastered }.count

        // Phase Clear: words 0-2 all mastered
        if progress.filter({ $0.wordPosition < 3 && $0.state == .mastered }).count == 3 {
            newBadges.insert(.phaseClear)
        }

        // Half Way: 6 words mastered
        if masteredCount >= 6 {
            newBadges.insert(.halfWay)
        }

        // Brain Wallet: all 12 mastered
        if masteredCount == 12 {
            newBadges.insert(.brainWallet)
        }

        // Perfect Recall: 3 consecutive full typing with no errors
        let fullTypingResults = quizHistory.filter {
            if case .fullTyping = $0.question.type { return true }
            return false
        }
        if fullTypingResults.count >= 3 {
            let lastThree = fullTypingResults.suffix(3)
            if lastThree.allSatisfy({ $0.isCorrect }) {
                newBadges.insert(.perfectRecall)
            }
        }

        // Streak badges
        if stats.currentStreak >= 7 || stats.longestStreak >= 7 {
            newBadges.insert(.streak7Day)
        }
        if stats.currentStreak >= 30 || stats.longestStreak >= 30 {
            newBadges.insert(.streak30Day)
        }

        // Iron Memory: full typing correct after 30+ days since mastered
        // (simplified: if all mastered and last full typing is correct)
        if masteredCount == 12, let lastFullTyping = fullTypingResults.last {
            if lastFullTyping.isCorrect {
                newBadges.insert(.ironMemory)
            }
        }

        return newBadges.subtracting(stats.unlockedBadges)
    }
}
