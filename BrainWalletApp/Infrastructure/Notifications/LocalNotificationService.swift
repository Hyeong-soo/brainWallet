import Foundation
import UserNotifications
import BrainWalletCore

final class LocalNotificationService: NotificationScheduler {
    private let center = UNUserNotificationCenter.current()

    func scheduleReviewNotification(for date: Date, wordPositions: [Int]) throws {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "notification.review.title")
        content.body = String(localized: "notification.review.body \(wordPositions.count)")
        content.sound = .default
        content.badge = NSNumber(value: wordPositions.count)

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: date
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let id = "review-\(date.timeIntervalSince1970)"
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)

        center.add(request)
    }

    func cancelAllNotifications() {
        center.removeAllPendingNotificationRequests()
    }

    func requestPermission() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            return false
        }
    }

    func scheduleStreakReminder(hour: Int = 20) {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "notification.streak.title")
        content.body = String(localized: "notification.streak.body")
        content.sound = .default

        var components = DateComponents()
        components.hour = hour
        components.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        let request = UNNotificationRequest(
            identifier: "streak-reminder",
            content: content,
            trigger: trigger
        )
        center.add(request)
    }

    func scheduleReviewReminders(from progress: [WordProgress]) {
        // Cancel existing review notifications
        center.removePendingNotificationRequests(withIdentifiers:
            progress.compactMap { p in
                guard let date = p.nextReviewDate else { return nil }
                return "review-\(date.timeIntervalSince1970)"
            }
        )

        // Schedule notifications for upcoming reviews
        let upcoming = progress.filter { $0.nextReviewDate != nil && $0.nextReviewDate! > Date() }
        let grouped = Dictionary(grouping: upcoming) { p -> Date in
            // Round to nearest hour for grouping
            let calendar = Calendar.current
            let components = calendar.dateComponents([.year, .month, .day, .hour], from: p.nextReviewDate!)
            return calendar.date(from: components) ?? p.nextReviewDate!
        }

        for (date, words) in grouped {
            try? scheduleReviewNotification(for: date, wordPositions: words.map(\.wordPosition))
        }
    }
}
