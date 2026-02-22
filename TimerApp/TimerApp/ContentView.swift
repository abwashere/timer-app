import SwiftUI

struct ContentView: View {
    @EnvironmentObject var timerManager: TimerManager
    @State private var selectedDuration: TimeInterval = 60  // Default to 1 minute
    @State private var isPickerExpanded: Bool = false
    @State private var showingSoundPicker = false

    // Dynamic color based on duration
    private var durationColor: Color {
        let minutes = selectedDuration / 60
        switch minutes {
        case 0..<2:
            return .green
        case 2..<6:
            return .yellow
        case 6..<11:
            return .orange
        default:
            return .red
        }
    }

    var body: some View {
        VStack {
            Spacer()

            if timerManager.state == .idle {
                // Show time input when idle
                TimeInputView(
                    duration: $selectedDuration,
                    isPickerExpanded: $isPickerExpanded
                )
                .transition(.opacity.combined(with: .scale(scale: 0.95)))

                Spacer()

                // START button
                Button(action: {
                    timerManager.start(duration: selectedDuration)
                    isPickerExpanded = false  // Collapse picker when starting
                }) {
                    Label("START", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                }
                .buttonStyle(.borderedProminent)
                .tint(durationColor)
                .animation(.easeInOut(duration: 0.4), value: durationColor)
                .padding(.horizontal, 24)
                .padding(.bottom, 40)

            } else {
                // Show countdown display and controls when running/paused
                TimerDisplayView(timerManager: timerManager)
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))

                Spacer()

                ControlsView(timerManager: timerManager)
                    .padding(.bottom, 40)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: timerManager.state)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .preferredColorScheme(.dark)
        .overlay(alignment: .topTrailing) {
            if timerManager.state == .idle {
                Button(action: {
                    showingSoundPicker = true
                }) {
                    Image(systemName: "gear")
                        .font(.title2)
                        .foregroundColor(.white)
                        .padding()
                }
            }
        }
        .sheet(isPresented: $showingSoundPicker) {
            SoundPickerView(timerManager: timerManager)
        }
        .onChange(of: timerManager.state) { newState in
            // Enable screen wake lock when timer is running
            // Disable when idle or paused to allow normal screen timeout
            UIApplication.shared.isIdleTimerDisabled = (newState == .running)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(TimerManager())
}
