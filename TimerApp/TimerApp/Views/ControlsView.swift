import SwiftUI

struct ControlsView: View {
    @ObservedObject var timerManager: TimerManager

    var body: some View {
        VStack(spacing: 16) {
            switch timerManager.state {
            case .idle:
                // Idle state now handled in ContentView with TimeInputView
                EmptyView()

            case .running:
                // PAUSE and STOP buttons
                HStack(spacing: 16) {
                    Button(action: {
                        timerManager.pause()
                    }) {
                        Label("PAUSE", systemImage: "pause.fill")
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)

                    Button(action: {
                        timerManager.stop()
                    }) {
                        Label("STOP", systemImage: "stop.fill")
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                }

            case .paused:
                // RESUME and RESTART buttons
                HStack(spacing: 16) {
                    Button(action: {
                        timerManager.resume()
                    }) {
                        Label("RESUME", systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)

                    Button(action: {
                        timerManager.restart()
                    }) {
                        Label("RESTART", systemImage: "arrow.counterclockwise")
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                    }
                    .buttonStyle(.bordered)
                    .tint(.orange)
                }

            case .completed:
                // RESTART and QUIT buttons
                HStack(spacing: 16) {
                    Button(action: {
                        timerManager.restart()
                    }) {
                        Label("RESTART", systemImage: "arrow.counterclockwise")
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)

                    Button(action: {
                        timerManager.quit()
                    }) {
                        Label("QUIT", systemImage: "xmark")
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                    }
                    .buttonStyle(.bordered)
                    .tint(.gray)
                }
            }
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - Previews

#Preview("Idle State") {
    ControlsView(timerManager: {
        let manager = TimerManager()
        return manager
    }())
    .preferredColorScheme(.dark)
    .padding()
}

#Preview("Running State") {
    ControlsView(timerManager: {
        let manager = TimerManager()
        manager.start(duration: 60)
        return manager
    }())
    .preferredColorScheme(.dark)
    .padding()
}

#Preview("Paused State") {
    ControlsView(timerManager: {
        let manager = TimerManager()
        manager.start(duration: 60)
        manager.pause()
        return manager
    }())
    .preferredColorScheme(.dark)
    .padding()
}
