import Foundation

public protocol NotificationScheduler: Sendable {
    func scheduleReviewNotification(for date: Date, wordPositions: [Int]) throws
    func cancelAllNotifications()
    func requestPermission() async -> Bool
}
