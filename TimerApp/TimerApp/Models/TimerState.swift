import Foundation

enum TimerState {
    case idle       // No timer set
    case running    // Countdown active
    case paused     // Countdown frozen
    case completed  // Timer finished, showing restart/quit options
}
