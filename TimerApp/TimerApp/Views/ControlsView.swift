import SwiftUI

struct ControlsView: View {
    @ObservedObject var timerManager: TimerManager

    var body: some View {
        VStack(spacing: 16) {
            switch timerManager.state {
            case .idle:
                // START button (will be enabled once TimeInputView is added in Plan 03)
                Button(action: {
                    // For now, start with a placeholder 60 second duration
                    // This will be replaced with user input in Plan 03
                    timerManager.start(duration: 60)
                }) {
                    Label("START", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)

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
                // RESUME and STOP buttons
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
                        timerManager.stop()
                    }) {
                        Label("STOP", systemImage: "stop.fill")
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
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
