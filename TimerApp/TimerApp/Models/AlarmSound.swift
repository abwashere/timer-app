import Foundation
import UserNotifications
import AudioToolbox

enum AlarmSound: String, CaseIterable, Identifiable {
    case chime = "alarm-chime"
    case bell = "alarm-bell"
    case beacon = "alarm-beacon"
    case radar = "alarm-radar"
    case signal = "alarm-signal"
    case alert = "alarm-alert"
    case pulse = "alarm-pulse"
    case bloom = "alarm-bloom"
    case fanfare = "alarm-fanfare"
    case ladder = "alarm-ladder"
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
        case .pulse:
            return "Pulse"
        case .bloom:
            return "Bloom"
        case .fanfare:
            return "Fanfare"
        case .ladder:
            return "Ladder"
        case .silent:
            return "Silent"
        }
    }

    var notificationSound: UNNotificationSound? {
        guard self != .silent else { return nil }
        // Use default system sound for now
        // TODO: Add custom .caf files to bundle for different sounds
        return UNNotificationSound.default
    }

    /// System sound ID for preview playback
    var previewSoundID: SystemSoundID {
        switch self {
        case .chime:
            return 1025  // Chime sound
        case .bell:
            return 1013  // Bell/ding sound
        case .beacon:
            return 1057  // Beacon-like tone
        case .radar:
            return 1052  // Radar-like pulse
        case .signal:
            return 1054  // Signal tone
        case .alert:
            return 1005  // Alert sound
        case .pulse:
            return 1020  // Anticipate/pulse
        case .bloom:
            return 1021  // Bloom sound
        case .fanfare:
            return 1029  // Fanfare sound
        case .ladder:
            return 1033  // Ladder sound
        case .silent:
            return 0
        }
    }
}
