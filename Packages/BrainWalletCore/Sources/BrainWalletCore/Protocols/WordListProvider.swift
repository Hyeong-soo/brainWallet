import Foundation

public protocol WordListProvider: Sendable {
    func loadWordList(for language: BIP39Language) -> [String]
}
