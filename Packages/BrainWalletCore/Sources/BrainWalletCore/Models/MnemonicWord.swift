import Foundation

public struct MnemonicWord: Codable, Equatable, Sendable {
    public let position: Int // 0-11
    public let word: String
    public let language: BIP39Language

    public init(position: Int, word: String, language: BIP39Language) {
        self.position = position
        self.word = word
        self.language = language
    }
}
