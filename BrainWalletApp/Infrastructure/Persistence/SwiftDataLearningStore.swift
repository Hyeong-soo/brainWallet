import Foundation
import SwiftData
import BrainWalletCore

@MainActor
final class SwiftDataLearningStore {
    private let modelContext: ModelContext

    init(modelContainer: ModelContainer) {
        self.modelContext = modelContainer.mainContext
    }

    func saveProgress(_ progress: [WordProgress]) throws {
        for wordProgress in progress {
            let position = wordProgress.wordPosition
            let descriptor = FetchDescriptor<WordProgressEntity>(
                predicate: #Predicate<WordProgressEntity> { $0.wordPosition == position }
            )
            if let existing = try? modelContext.fetch(descriptor).first {
                existing.stateData = (try? JSONEncoder().encode(wordProgress.state)) ?? Data()
                existing.nextReviewDate = wordProgress.nextReviewDate
                existing.correctCount = wordProgress.correctCount
                existing.incorrectCount = wordProgress.incorrectCount
                existing.lastReviewedAt = wordProgress.lastReviewedAt
            } else {
                modelContext.insert(WordProgressEntity(from: wordProgress))
            }
        }
        try modelContext.save()
    }

    func loadProgress() throws -> [WordProgress] {
        let descriptor = FetchDescriptor<WordProgressEntity>(
            sortBy: [SortDescriptor(\.wordPosition)]
        )
        let entities = try modelContext.fetch(descriptor)
        return entities.map { $0.toWordProgress() }
    }

    func saveQuizResult(_ result: QuizResult) throws {
        modelContext.insert(QuizResultEntity(from: result))
        try modelContext.save()
    }

    func loadQuizHistory() throws -> [QuizResult] {
        let descriptor = FetchDescriptor<QuizResultEntity>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        let entities = try modelContext.fetch(descriptor)
        return entities.compactMap { $0.toQuizResult() }
    }
}
