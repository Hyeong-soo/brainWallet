import Foundation

public struct BundledWordListProvider: WordListProvider, Sendable {
    public init() {}

    public func loadWordList(for language: BIP39Language) -> [String] {
        guard let url = Bundle.module.url(
            forResource: language.fileName,
            withExtension: "txt",
            subdirectory: "Wordlists"
        ) else {
            return []
        }
        guard let content = try? String(contentsOf: url, encoding: .utf8) else {
            return []
        }
        return content
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
}
