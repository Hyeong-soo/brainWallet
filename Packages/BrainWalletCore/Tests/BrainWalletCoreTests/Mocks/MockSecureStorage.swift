import Foundation
@testable import BrainWalletCore

final class MockSecureStorage: SecureStorage, @unchecked Sendable {
    private var storedWords: [MnemonicWord]?

    func saveMnemonic(_ words: [MnemonicWord]) throws {
        storedWords = words
    }

    func loadMnemonic() throws -> [MnemonicWord]? {
        storedWords
    }

    func deleteMnemonic() throws {
        storedWords = nil
    }

    func hasMnemonic() -> Bool {
        storedWords != nil
    }
}
