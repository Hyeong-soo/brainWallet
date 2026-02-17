import Foundation
@testable import BrainWalletCore

final class MockDateProvider: DateProviding, @unchecked Sendable {
    var now: Date

    init(now: Date = Date()) {
        self.now = now
    }

    func advance(by interval: TimeInterval) {
        now = now.addingTimeInterval(interval)
    }
}
