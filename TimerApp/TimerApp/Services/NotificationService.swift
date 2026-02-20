import Foundation
import UserNotifications

class NotificationService {
    static let shared = NotificationService()

    private let notificationCenter = UNUserNotificationCenter.current()
    private let timerNotificationId = "timer-completion"

    private init() {}

    func requestAuthorization() async -> Bool {
        do {
            return try await notificationCenter.requestAuthorization(options: [.alert, .sound])
        } catch {
            return false
        }
    }

    func scheduleTimerNotification(fireIn seconds: TimeInterval, sound: AlarmSound) {
        // Guard against invalid interval (must be > 0)
        guard seconds > 0 else { return }

        let content = UNMutableNotificationContent()
        content.title = "Timer Complete"
        content.body = "Your timer has finished"

        // Set sound based on AlarmSound selection
        if sound == .silent {
            content.sound = nil
        } else {
            content.sound = sound.notificationSound
        }

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: seconds,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: timerNotificationId,
            content: content,
            trigger: trigger
        )

        notificationCenter.add(request)
    }

    func cancelTimerNotification() {
        notificationCenter.removePendingNotificationRequests(
            withIdentifiers: [timerNotificationId]
        )
    }

    func checkAuthorizationStatus() async -> UNAuthorizationStatus {
        let settings = await notificationCenter.notificationSettings()
        return settings.authorizationStatus
    }
}
