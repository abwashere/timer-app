import Foundation

enum TimerState {
    case idle       // No timer set
    case running    // Countdown active
    case paused     // Countdown frozen
}
