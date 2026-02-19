import SwiftUI

struct ContentView: View {
    @StateObject private var timerManager = TimerManager()

    var body: some View {
        VStack(spacing: 20) {
            Text("Timer App")
                .font(.largeTitle)
                .padding()

            Text(timeString(from: timerManager.remainingTime))
                .font(.system(size: 48, weight: .bold, design: .monospaced))

            Text("State: \(stateString(timerManager.state))")
                .font(.caption)
                .foregroundColor(.secondary)

            HStack(spacing: 20) {
                Button("Start 60s") {
                    timerManager.start(duration: 60)
                }
                .disabled(timerManager.state != .idle)

                Button("Pause") {
                    timerManager.pause()
                }
                .disabled(timerManager.state != .running)

                Button("Resume") {
                    timerManager.resume()
                }
                .disabled(timerManager.state != .paused)

                Button("Stop") {
                    timerManager.stop()
                }
                .disabled(timerManager.state == .idle)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        let tenths = Int((timeInterval - floor(timeInterval)) * 10)
        return String(format: "%02d:%02d.%d", minutes, seconds, tenths)
    }

    private func stateString(_ state: TimerState) -> String {
        switch state {
        case .idle: return "idle"
        case .running: return "running"
        case .paused: return "paused"
        }
    }
}

#Preview {
    ContentView()
}
