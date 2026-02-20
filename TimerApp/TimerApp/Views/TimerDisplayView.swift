import SwiftUI

struct TimerDisplayView: View {
    @ObservedObject var timerManager: TimerManager

    // Dynamic color based on remaining time
    private var timeColor: Color {
        ProgressRingView.color(forRemainingTime: timerManager.remainingTime)
    }

    var body: some View {
        ZStack {
            // Progress ring behind the time display
            ProgressRingView(
                progress: timerManager.progress,
                progressColor: timeColor
            )
            .frame(width: 280, height: 280)

            // Time display centered
            VStack(spacing: 8) {
                Text("TIME REMAINING")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
                    .tracking(1.5)

                Text(formattedTime)
                    .font(.system(size: 72, weight: .light))
                    .monospacedDigit()
                    .foregroundColor(timeColor)
                    .animation(.easeInOut(duration: 0.4), value: timeColor)
            }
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
