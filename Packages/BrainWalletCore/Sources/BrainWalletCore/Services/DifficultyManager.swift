import Foundation

public struct DifficultyManager: Sendable {
    public init() {}

    /// Determine the appropriate difficulty level for a phase based on progress.
    public func currentDifficulty(
        for phase: WordPhase,
        progress: [WordProgress]
    ) -> DifficultyLevel {
        let positions = phase.wordPositions
        let relevantProgress = progress.filter { positions.contains($0.wordPosition) }

        // If no progress yet, start at level 1
        guard !relevantProgress.isEmpty else { return .level1 }

        let accuracy = overallAccuracy(for: relevantProgress)
        let totalAttempts = relevantProgress.reduce(0) { $0 + $1.correctCount + $1.incorrectCount }

        // Need minimum attempts before escalating
        guard totalAttempts >= 3 else { return .level1 }

        // Integration phase uses higher difficulty levels
        if phase == .integration {
            if accuracy >= 0.9 { return .level7 }
            if accuracy >= 0.7 { return .level6 }
            return .level5
        }

        // Regular phases: escalate based on accuracy
        if accuracy >= 0.95 && totalAttempts >= 15 { return .level4 }
        if accuracy >= 0.85 && totalAttempts >= 10 { return .level3 }
        if accuracy >= 0.7 && totalAttempts >= 5 { return .level2 }
        return .level1
    }

    private func overallAccuracy(for progress: [WordProgress]) -> Double {
        let totalCorrect = progress.reduce(0) { $0 + $1.correctCount }
        let totalAttempts = progress.reduce(0) { $0 + $1.correctCount + $1.incorrectCount }
        guard totalAttempts > 0 else { return 0 }
        return Double(totalCorrect) / Double(totalAttempts)
    }
}
