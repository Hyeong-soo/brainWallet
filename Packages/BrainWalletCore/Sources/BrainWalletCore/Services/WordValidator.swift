import Foundation

public struct WordValidator: Sendable {
    private let wordListProvider: WordListProvider

    public init(wordListProvider: WordListProvider) {
        self.wordListProvider = wordListProvider
    }

    public func validate(word: String, language: BIP39Language) -> Bool {
        let trimmed = word.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmed.isEmpty else { return false }
        let wordList = wordListProvider.loadWordList(for: language)
        return wordList.contains(trimmed)
    }

    public func validateAll(words: [String], language: BIP39Language) -> Bool {
        guard words.count == 12 else { return false }
        return words.allSatisfy { validate(word: $0, language: language) }
    }

    public func autocomplete(prefix: String, language: BIP39Language, limit: Int = 5) -> [String] {
        let trimmed = prefix.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmed.isEmpty else { return [] }
        let wordList = wordListProvider.loadWordList(for: language)
        return Array(
            wordList.filter { $0.hasPrefix(trimmed) }
                .prefix(limit)
        )
    }
}
