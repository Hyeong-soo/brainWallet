import Foundation

public struct PhaseManager: Sendable {
    public init() {}

    /// Determine the current active phase based on progress.
    public func currentPhase(from progress: [WordProgress]) -> WordPhase {
        for phase in [WordPhase.phase1, .phase2, .phase3, .phase4] {
            if !isPhaseCompleted(phase, progress: progress) {
                return phase
            }
        }
        return .integration
    }

    /// Check if a phase is unlocked.
    /// Phase 1 is always unlocked. Others require the previous phase to be completed.
    public func isPhaseUnlocked(_ phase: WordPhase, progress: [WordProgress]) -> Bool {
        switch phase {
        case .phase1:
            return true
        case .phase2:
            return isPhaseCompleted(.phase1, progress: progress)
        case .phase3:
            return isPhaseCompleted(.phase2, progress: progress)
        case .phase4:
            return isPhaseCompleted(.phase3, progress: progress)
        case .integration:
            return isPhaseCompleted(.phase4, progress: progress)
        }
    }

    /// Check if all words in a phase are mastered.
    public func isPhaseCompleted(_ phase: WordPhase, progress: [WordProgress]) -> Bool {
        let positions = phase.wordPositions
        return positions.allSatisfy { position in
            guard let wordProgress = progress.first(where: { $0.wordPosition == position }) else {
                return false
            }
            return wordProgress.state == .mastered
        }
    }

    /// Check if the next phase can be unlocked.
    public func canUnlockNextPhase(
        currentPhase: WordPhase,
        progress: [WordProgress]
    ) -> Bool {
        guard let nextPhase = currentPhase.next else { return false }
        return isPhaseUnlocked(nextPhase, progress: progress)
    }

    /// Get all unlocked phases.
    public func unlockedPhases(from progress: [WordProgress]) -> [WordPhase] {
        WordPhase.allCases.filter { isPhaseUnlocked($0, progress: progress) }
    }

    /// Get completion percentage for a phase (0.0 - 1.0).
    public func phaseCompletionPercentage(
        _ phase: WordPhase,
        progress: [WordProgress]
    ) -> Double {
        let positions = phase.wordPositions
        let masteredCount = positions.filter { position in
            guard let wordProgress = progress.first(where: { $0.wordPosition == position }) else {
                return false
            }
            return wordProgress.state == .mastered
        }.count
        return Double(masteredCount) / Double(positions.count)
    }
}
