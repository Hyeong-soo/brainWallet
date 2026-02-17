import Foundation

public protocol SecureStorage: Sendable {
    func saveMnemonic(_ words: [MnemonicWord]) throws
    func loadMnemonic() throws -> [MnemonicWord]?
    func deleteMnemonic() throws
    func hasMnemonic() -> Bool
}
