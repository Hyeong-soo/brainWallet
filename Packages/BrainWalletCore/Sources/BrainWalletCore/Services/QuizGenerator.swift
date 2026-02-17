import Foundation

public struct QuizGenerator: Sendable {
    private let dateProvider: DateProviding

    public init(dateProvider: DateProviding = SystemDateProvider()) {
        self.dateProvider = dateProvider
    }

    /// Generate a quiz question for a given phase and difficulty.
    public func generateQuiz(
        for phase: WordPhase,
        difficulty: DifficultyLevel,
        allWords: [MnemonicWord]
    ) -> QuizQuestion {
        let targetPositions = phase.wordPositions
        let targetWords = allWords.filter { targetPositions.contains($0.position) }

        switch difficulty {
        case .level1:
            return generateFillInBlank(
                blanks: 1,
                withChoices: true,
                targetWords: targetWords,
                allWords: allWords
            )
        case .level2:
            return generateFillInBlank(
                blanks: 2,
                withChoices: true,
                targetWords: targetWords,
                allWords: allWords
            )
        case .level3:
            return generateFillInBlank(
                blanks: 3,
                withChoices: false,
                targetWords: targetWords,
                allWords: allWords
            )
        case .level4:
            return generateSequenceOrdering(
                words: targetWords
            )
        case .level5:
            return generatePositionRecall(
                from: targetWords
            )
        case .level6:
            return generateSequenceOrdering(
                words: allWords
            )
        case .level7:
            return generateFullTyping(allWords: allWords)
        }
    }

    // MARK: - Private Generators

    private func generateFillInBlank(
        blanks: Int,
        withChoices: Bool,
        targetWords: [MnemonicWord],
        allWords: [MnemonicWord]
    ) -> QuizQuestion {
        let blankedWords = Array(targetWords.shuffled().prefix(blanks))
        let blankedPositions = blankedWords.map(\.position)
        let correctAnswers = blankedWords.map(\.word)

        var choices: [String]?
        if withChoices {
            let distractors = allWords
                .filter { !blankedPositions.contains($0.position) }
                .shuffled()
                .prefix(4 - blanks)
                .map(\.word)
            choices = (correctAnswers + distractors).shuffled()
        }

        return QuizQuestion(
            type: .fillInBlank(blankedPositions: blankedPositions, choices: choices),
            difficulty: blanks == 1 ? .level1 : (blanks == 2 ? .level2 : .level3),
            targetPositions: blankedPositions,
            correctAnswers: correctAnswers,
            timestamp: dateProvider.now
        )
    }

    private func generateSequenceOrdering(
        words: [MnemonicWord]
    ) -> QuizQuestion {
        let sorted = words.sorted { $0.position < $1.position }
        return QuizQuestion(
            type: .sequenceOrdering(wordCount: words.count),
            difficulty: words.count <= 3 ? .level4 : .level6,
            targetPositions: sorted.map(\.position),
            correctAnswers: sorted.map(\.word),
            timestamp: dateProvider.now
        )
    }

    private func generatePositionRecall(
        from words: [MnemonicWord]
    ) -> QuizQuestion {
        let word = words.randomElement()!
        return QuizQuestion(
            type: .positionRecall(position: word.position),
            difficulty: .level5,
            targetPositions: [word.position],
            correctAnswers: [word.word],
            timestamp: dateProvider.now
        )
    }

    private func generateFullTyping(
        allWords: [MnemonicWord]
    ) -> QuizQuestion {
        let sorted = allWords.sorted { $0.position < $1.position }
        return QuizQuestion(
            type: .fullTyping,
            difficulty: .level7,
            targetPositions: sorted.map(\.position),
            correctAnswers: sorted.map(\.word),
            timestamp: dateProvider.now
        )
    }
}
