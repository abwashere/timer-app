import SwiftUI
import UserNotifications

class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Don't show notification when app is in foreground (sound plays directly)
        completionHandler([])
    }
}

@main
struct TimerApp: App {
    @Environment(\.scenePhase) var scenePhase
    @StateObject private var timerManager = TimerManager()

    init() {
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(timerManager)
                .preferredColorScheme(.dark)
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                // App returned to foreground
                // Date-based calculation handles UI update automatically
                // No action needed - Timer.publish will resume if running
            }
        }
    }
}
