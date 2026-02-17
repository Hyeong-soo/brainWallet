import Testing
import Foundation
@testable import BrainWalletCore

@Suite("QuizGenerator Tests")
struct QuizGeneratorTests {
    let generator = QuizGenerator()
    let allWords: [MnemonicWord]

    init() {
        let wordList = ["abandon", "ability", "able", "about", "above", "absent",
                        "absorb", "abstract", "absurd", "abuse", "access", "accident"]
        allWords = wordList.enumerated().map {
            MnemonicWord(position: $0.offset, word: $0.element, language: .english)
        }
    }

    // MARK: - Level 1: Fill-in-Blank with choices

    @Test("Level 1 generates fill-in-blank with 1 blank and choices")
    func level1FillInBlank() {
        let quiz = generator.generateQuiz(for: .phase1, difficulty: .level1, allWords: allWords)
        if case .fillInBlank(let positions, let choices) = quiz.type {
            #expect(positions.count == 1)
            #expect(choices != nil)
            #expect(choices!.count >= 2)
            // Correct answer must be in choices
            #expect(choices!.contains(quiz.correctAnswers[0]))
        } else {
            Issue.record("Expected fillInBlank quiz type")
        }
    }

    // MARK: - Level 2: Fill-in-Blank with 2 blanks

    @Test("Level 2 generates fill-in-blank with 2 blanks")
    func level2FillInBlank() {
        let quiz = generator.generateQuiz(for: .phase1, difficulty: .level2, allWords: allWords)
        if case .fillInBlank(let positions, _) = quiz.type {
            #expect(positions.count == 2)
        } else {
            Issue.record("Expected fillInBlank quiz type")
        }
    }

    // MARK: - Level 3: Fill-in-Blank without choices

    @Test("Level 3 generates fill-in-blank with 3 blanks and no choices")
    func level3NoChoices() {
        let quiz = generator.generateQuiz(for: .phase1, difficulty: .level3, allWords: allWords)
        if case .fillInBlank(let positions, let choices) = quiz.type {
            #expect(positions.count == 3)
            #expect(choices == nil)
        } else {
            Issue.record("Expected fillInBlank quiz type")
        }
    }

    // MARK: - Level 4: Sequence Ordering (3 words)

    @Test("Level 4 generates sequence ordering for 3 words")
    func level4Ordering() {
        let quiz = generator.generateQuiz(for: .phase1, difficulty: .level4, allWords: allWords)
        if case .sequenceOrdering(let count) = quiz.type {
            #expect(count == 3)
        } else {
            Issue.record("Expected sequenceOrdering quiz type")
        }
    }

    // MARK: - Level 5: Position Recall

    @Test("Level 5 generates position recall")
    func level5PositionRecall() {
        let quiz = generator.generateQuiz(for: .phase1, difficulty: .level5, allWords: allWords)
        if case .positionRecall(let position) = quiz.type {
            #expect((0...2).contains(position)) // Phase 1 words
            #expect(quiz.correctAnswers.count == 1)
        } else {
            Issue.record("Expected positionRecall quiz type")
        }
    }

    // MARK: - Level 6: Sequence Ordering (12 words)

    @Test("Level 6 generates sequence ordering for all 12 words")
    func level6FullOrdering() {
        let quiz = generator.generateQuiz(for: .integration, difficulty: .level6, allWords: allWords)
        if case .sequenceOrdering(let count) = quiz.type {
            #expect(count == 12)
        } else {
            Issue.record("Expected sequenceOrdering quiz type")
        }
    }

    // MARK: - Level 7: Full Typing

    @Test("Level 7 generates full typing")
    func level7FullTyping() {
        let quiz = generator.generateQuiz(for: .integration, difficulty: .level7, allWords: allWords)
        if case .fullTyping = quiz.type {
            #expect(quiz.correctAnswers.count == 12)
            #expect(quiz.correctAnswers[0] == "abandon")
            #expect(quiz.correctAnswers[11] == "accident")
        } else {
            Issue.record("Expected fullTyping quiz type")
        }
    }

    // MARK: - Distractor Validation

    @Test("Distractors never include the correct answer's position")
    func distractorsExcludeCorrect() {
        for _ in 0..<10 { // Run multiple times for randomness
            let quiz = generator.generateQuiz(for: .phase1, difficulty: .level1, allWords: allWords)
            if case .fillInBlank(let positions, let choices) = quiz.type, let choices {
                let correctWords = positions.map { pos in
                    allWords.first { $0.position == pos }!.word
                }
                let distractors = choices.filter { !correctWords.contains($0) }
                for distractor in distractors {
                    let distractorPositions = allWords
                        .filter { $0.word == distractor }
                        .map(\.position)
                    for dp in distractorPositions {
                        #expect(!positions.contains(dp))
                    }
                }
            }
        }
    }
}
