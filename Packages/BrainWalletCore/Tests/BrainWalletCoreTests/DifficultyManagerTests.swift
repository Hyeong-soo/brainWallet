import Testing
import Foundation
@testable import BrainWalletCore

@Suite("DifficultyManager Tests")
struct DifficultyManagerTests {
    let manager = DifficultyManager()

    @Test("No progress returns level 1")
    func noProgressLevel1() {
        let progress = (0..<12).map { WordProgress(wordPosition: $0) }
        let difficulty = manager.currentDifficulty(for: .phase1, progress: progress)
        #expect(difficulty == .level1)
    }

    @Test("Few attempts stay at level 1")
    func fewAttempts() {
        var progress = (0..<12).map { WordProgress(wordPosition: $0) }
        progress[0].correctCount = 2
        let difficulty = manager.currentDifficulty(for: .phase1, progress: progress)
        #expect(difficulty == .level1)
    }

    @Test("High accuracy with enough attempts escalates difficulty")
    func escalatesDifficulty() {
        var progress = (0..<12).map { WordProgress(wordPosition: $0) }
        // Give high accuracy to phase 1 words
        for i in 0...2 {
            progress[i].correctCount = 5
            progress[i].incorrectCount = 1
        }
        let difficulty = manager.currentDifficulty(for: .phase1, progress: progress)
        #expect(difficulty.rawValue >= 2)
    }

    @Test("Integration phase uses higher difficulty levels")
    func integrationHigherDifficulty() {
        var progress = (0..<12).map { WordProgress(wordPosition: $0) }
        for i in 0...11 {
            progress[i].correctCount = 10
            progress[i].incorrectCount = 1
        }
        let difficulty = manager.currentDifficulty(for: .integration, progress: progress)
        #expect(difficulty.rawValue >= 5)
    }
}
