import SwiftUI

struct TimerDisplayView: View {
    @ObservedObject var timerManager: TimerManager

    var body: some View {
        VStack(spacing: 8) {
            // Optional label for context
            Text("TIME REMAINING")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.gray)
                .tracking(1.5)

            // Large countdown display
            Text(formattedTime)
                .font(.system(size: 72, weight: .light))
                .monospacedDigit()
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // Format remainingTime as MM:SS
    private var formattedTime: String {
        let totalSeconds = Int(timerManager.remainingTime)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - Previews

#Preview("Default") {
    TimerDisplayView(timerManager: {
        let manager = TimerManager()
        return manager
    }())
    .preferredColorScheme(.dark)
}

#Preview("With Time") {
    TimerDisplayView(timerManager: {
        let manager = TimerManager()
        manager.start(duration: 60)
        return manager
    }())
    .preferredColorScheme(.dark)
}

#Preview("Long Duration") {
    TimerDisplayView(timerManager: {
        let manager = TimerManager()
        manager.start(duration: 599)
        return manager
    }())
    .preferredColorScheme(.dark)
}
