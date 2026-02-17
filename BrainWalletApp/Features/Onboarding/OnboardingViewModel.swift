import SwiftUI
import BrainWalletCore

enum OnboardingStep: Int, CaseIterable {
    case welcome
    case languageSelection
    case mnemonicInput
    case mnemonicConfirm
    case complete
}

@MainActor
@Observable
final class OnboardingViewModel {
    var currentStep: OnboardingStep = .welcome
    var selectedLanguage: BIP39Language = .english
    var inputWords: [String] = Array(repeating: "", count: 12)
    var validationErrors: [Int: Bool] = [:]
    var isProcessing = false
    var errorMessage: String?

    private let appState: AppState

    init(appState: AppState) {
        self.appState = appState
        self.selectedLanguage = appState.selectedLanguage
    }

    var allWordsValid: Bool {
        inputWords.allSatisfy { word in
            !word.isEmpty && appState.wordValidator.validate(word: word, language: selectedLanguage)
        }
    }

    func validateWord(at index: Int) {
        let word = inputWords[index]
        if word.isEmpty {
            validationErrors[index] = nil
        } else {
            validationErrors[index] = appState.wordValidator.validate(word: word, language: selectedLanguage)
        }
    }

    func autocomplete(prefix: String) -> [String] {
        appState.wordValidator.autocomplete(prefix: prefix, language: selectedLanguage)
    }

    func nextStep() {
        guard let nextIndex = OnboardingStep(rawValue: currentStep.rawValue + 1) else { return }
        withAnimation {
            currentStep = nextIndex
        }
    }

    func completeOnboarding() {
        appState.isOnboardingComplete = true
        appState.loadData()
    }

    func previousStep() {
        guard let prevIndex = OnboardingStep(rawValue: currentStep.rawValue - 1) else { return }
        withAnimation {
            currentStep = prevIndex
        }
    }

    func saveMnemonic() async {
        isProcessing = true
        errorMessage = nil

        do {
            let words = inputWords.enumerated().map { index, word in
                MnemonicWord(
                    position: index,
                    word: word.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
                    language: selectedLanguage
                )
            }
            try appState.keychainService.saveMnemonic(words)
            appState.mnemonicWords = words
            appState.selectedLanguage = selectedLanguage
            appState.progress = appState.spacedRepetitionEngine.initializeProgress()
            appState.saveProgress(appState.progress)

            // Clear clipboard for security
            UIPasteboard.general.string = ""

            // Request notification permission
            _ = await appState.notificationService.requestPermission()
            appState.scheduleNotifications()

            nextStep()
        } catch {
            errorMessage = error.localizedDescription
        }

        isProcessing = false
    }
}
