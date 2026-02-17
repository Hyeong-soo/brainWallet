import Foundation
@testable import BrainWalletCore

final class MockNotificationScheduler: NotificationScheduler, @unchecked Sendable {
    var scheduledNotifications: [(date: Date, wordPositions: [Int])] = []
    var permissionGranted = true
    var allCancelled = false

    func scheduleReviewNotification(for date: Date, wordPositions: [Int]) throws {
        scheduledNotifications.append((date: date, wordPositions: wordPositions))
    }

    func cancelAllNotifications() {
        scheduledNotifications.removeAll()
        allCancelled = true
    }

    func requestPermission() async -> Bool {
        permissionGranted
    }
}
