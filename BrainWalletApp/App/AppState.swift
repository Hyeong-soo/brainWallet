import SwiftUI
import SwiftData
import BrainWalletCore

@MainActor
@Observable
final class AppState {
    var isOnboardingComplete: Bool = UserDefaults.standard.bool(forKey: "isOnboardingComplete") {
        didSet { UserDefaults.standard.set(isOnboardingComplete, forKey: "isOnboardingComplete") }
    }

    var selectedLanguage: BIP39Language = {
        guard let raw = UserDefaults.standard.string(forKey: "selectedLanguage"),
              let lang = BIP39Language(rawValue: raw)
        else { return .english }
        return lang
    }() {
        didSet { UserDefaults.standard.set(selectedLanguage.rawValue, forKey: "selectedLanguage") }
    }

    let keychainService = KeychainService()
    let authService = BiometricAuthService()
    let spacedRepetitionEngine: SpacedRepetitionEngine
    let phaseManager = PhaseManager()
    let difficultyManager = DifficultyManager()
    let quizGenerator: QuizGenerator
    let gamificationEngine = GamificationEngine()
    let streakCalculator: StreakCalculator
    let wordValidator: WordValidator
    let notificationService = LocalNotificationService()

    var learningStore: SwiftDataLearningStore?

    var progress: [WordProgress] = []
    var gamificationStats: GamificationStats = GamificationStats()
    var mnemonicWords: [MnemonicWord] = []

    init() {
        let dateProvider = SystemDateProvider()
        spacedRepetitionEngine = SpacedRepetitionEngine(dateProvider: dateProvider)
        quizGenerator = QuizGenerator(dateProvider: dateProvider)
        streakCalculator = StreakCalculator(dateProvider: dateProvider)
        wordValidator = WordValidator(wordListProvider: BundledWordListProvider())
    }

    func configure(modelContainer: ModelContainer) {
        learningStore = SwiftDataLearningStore(modelContainer: modelContainer)
    }

    func loadData() {
        // Try SwiftData first, fall back to UserDefaults migration
        if let store = learningStore {
            let stored = (try? store.loadProgress()) ?? []
            if stored.isEmpty {
                // Migrate from UserDefaults if exists
                if let data = UserDefaults.standard.data(forKey: "wordProgress"),
                   let legacy = try? JSONDecoder().decode([WordProgress].self, from: data) {
                    progress = legacy
                    try? store.saveProgress(legacy)
                    UserDefaults.standard.removeObject(forKey: "wordProgress")
                } else {
                    progress = spacedRepetitionEngine.initializeProgress()
                }
            } else {
                progress = stored
            }
        } else {
            progress = (try? loadLegacyProgress()) ?? spacedRepetitionEngine.initializeProgress()
        }

        gamificationStats = loadGamificationStats()
        mnemonicWords = (try? keychainService.loadMnemonic()) ?? []
    }

    func saveProgress(_ progress: [WordProgress]) {
        self.progress = progress
        if let store = learningStore {
            try? store.saveProgress(progress)
        } else {
            if let data = try? JSONEncoder().encode(progress) {
                UserDefaults.standard.set(data, forKey: "wordProgress")
            }
        }
    }

    func saveQuizResult(_ result: QuizResult) {
        try? learningStore?.saveQuizResult(result)
    }

    func loadQuizHistory() -> [QuizResult] {
        (try? learningStore?.loadQuizHistory()) ?? []
    }

    func clearSensitiveData() {
        mnemonicWords = []
    }

    func scheduleNotifications() {
        notificationService.scheduleReviewReminders(from: progress)
        notificationService.scheduleStreakReminder()
    }

    func saveGamificationStats() {
        if let data = try? JSONEncoder().encode(gamificationStats) {
            UserDefaults.standard.set(data, forKey: "gamificationStats")
        }
    }

    func loadGamificationStats() -> GamificationStats {
        guard let data = UserDefaults.standard.data(forKey: "gamificationStats"),
              let stats = try? JSONDecoder().decode(GamificationStats.self, from: data)
        else { return GamificationStats() }
        return stats
    }

    private func loadLegacyProgress() throws -> [WordProgress]? {
        guard let data = UserDefaults.standard.data(forKey: "wordProgress") else { return nil }
        return try JSONDecoder().decode([WordProgress].self, from: data)
    }
}
