import Foundation
import UserNotifications

enum AlarmSound: String, CaseIterable, Identifiable {
    case chime = "alarm-chime"
    case bell = "alarm-bell"
    case beacon = "alarm-beacon"
    case radar = "alarm-radar"
    case signal = "alarm-signal"
    case alert = "alarm-alert"
    case silent = "silent"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .chime:
            return "Chime"
        case .bell:
            return "Bell"
        case .beacon:
            return "Beacon"
        case .radar:
            return "Radar"
        case .signal:
            return "Signal"
        case .alert:
            return "Alert"
        case .silent:
            return "Silent"
        }
    }

    var notificationSound: UNNotificationSound? {
        guard self != .silent else { return nil }
        return UNNotificationSound(named: UNNotificationSoundName(rawValue + ".caf"))
    }
}
