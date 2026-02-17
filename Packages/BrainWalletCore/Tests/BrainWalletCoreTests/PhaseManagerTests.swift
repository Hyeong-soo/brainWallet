import Testing
import Foundation
@testable import BrainWalletCore

@Suite("PhaseManager Tests")
struct PhaseManagerTests {
    let manager = PhaseManager()

    // MARK: - Phase Unlock

    @Test("Phase 1 is always unlocked")
    func phase1AlwaysUnlocked() {
        let progress = (0..<12).map { WordProgress(wordPosition: $0) }
        #expect(manager.isPhaseUnlocked(.phase1, progress: progress))
    }

    @Test("Phase 2 is locked when Phase 1 not completed")
    func phase2LockedWhenPhase1Incomplete() {
        let progress = (0..<12).map { WordProgress(wordPosition: $0) }
        #expect(!manager.isPhaseUnlocked(.phase2, progress: progress))
    }

    @Test("Phase 2 unlocks when Phase 1 words are mastered")
    func phase2UnlocksWhenPhase1Complete() {
        var progress = (0..<12).map { WordProgress(wordPosition: $0) }
        // Master words 0, 1, 2 (Phase 1)
        for i in 0...2 {
            progress[i].state = .mastered
        }
        #expect(manager.isPhaseUnlocked(.phase2, progress: progress))
    }

    @Test("Integration phase locked until all 4 phases complete")
    func integrationLockedUntilAllComplete() {
        var progress = (0..<12).map { WordProgress(wordPosition: $0) }
        // Master phases 1-3 but not 4
        for i in 0...8 {
            progress[i].state = .mastered
        }
        #expect(!manager.isPhaseUnlocked(.integration, progress: progress))

        // Now master phase 4
        for i in 9...11 {
            progress[i].state = .mastered
        }
        #expect(manager.isPhaseUnlocked(.integration, progress: progress))
    }

    // MARK: - Phase Completion

    @Test("Phase is not completed when some words are still learning")
    func phaseNotCompletedWithLearning() {
        var progress = (0..<12).map { WordProgress(wordPosition: $0) }
        progress[0].state = .mastered
        progress[1].state = .learning(currentInterval: .day1)
        progress[2].state = .mastered
        #expect(!manager.isPhaseCompleted(.phase1, progress: progress))
    }

    @Test("Phase is completed when all words are mastered")
    func phaseCompletedWhenAllMastered() {
        var progress = (0..<12).map { WordProgress(wordPosition: $0) }
        for i in 0...2 {
            progress[i].state = .mastered
        }
        #expect(manager.isPhaseCompleted(.phase1, progress: progress))
    }

    // MARK: - Current Phase

    @Test("Current phase is phase1 when nothing learned")
    func currentPhaseInitial() {
        let progress = (0..<12).map { WordProgress(wordPosition: $0) }
        #expect(manager.currentPhase(from: progress) == .phase1)
    }

    @Test("Current phase advances when previous phase mastered")
    func currentPhaseAdvances() {
        var progress = (0..<12).map { WordProgress(wordPosition: $0) }
        for i in 0...2 {
            progress[i].state = .mastered
        }
        #expect(manager.currentPhase(from: progress) == .phase2)
    }

    @Test("Current phase is integration when all phases mastered")
    func currentPhaseIntegration() {
        var progress = (0..<12).map { WordProgress(wordPosition: $0) }
        for i in 0...11 {
            progress[i].state = .mastered
        }
        #expect(manager.currentPhase(from: progress) == .integration)
    }

    // MARK: - Completion Percentage

    @Test("Phase completion percentage is 0 for new words")
    func completionZero() {
        let progress = (0..<12).map { WordProgress(wordPosition: $0) }
        #expect(manager.phaseCompletionPercentage(.phase1, progress: progress) == 0.0)
    }

    @Test("Phase completion percentage is correct for partial mastery")
    func completionPartial() {
        var progress = (0..<12).map { WordProgress(wordPosition: $0) }
        progress[0].state = .mastered
        let pct = manager.phaseCompletionPercentage(.phase1, progress: progress)
        #expect(pct > 0.33 - 0.01 && pct < 0.34)
    }

    @Test("Phase completion percentage is 1.0 when all mastered")
    func completionFull() {
        var progress = (0..<12).map { WordProgress(wordPosition: $0) }
        for i in 0...2 {
            progress[i].state = .mastered
        }
        #expect(manager.phaseCompletionPercentage(.phase1, progress: progress) == 1.0)
    }

    // MARK: - Unlocked Phases

    @Test("Only phase1 unlocked initially")
    func unlockedPhasesInitial() {
        let progress = (0..<12).map { WordProgress(wordPosition: $0) }
        let unlocked = manager.unlockedPhases(from: progress)
        #expect(unlocked == [.phase1])
    }

    @Test("Multiple phases unlocked when earlier phases completed")
    func multipleUnlocked() {
        var progress = (0..<12).map { WordProgress(wordPosition: $0) }
        for i in 0...5 {
            progress[i].state = .mastered
        }
        let unlocked = manager.unlockedPhases(from: progress)
        #expect(unlocked.contains(.phase1))
        #expect(unlocked.contains(.phase2))
        #expect(unlocked.contains(.phase3))
        #expect(!unlocked.contains(.phase4))
    }
}
