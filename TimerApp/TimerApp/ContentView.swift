import SwiftUI

struct ContentView: View {
    @StateObject private var timerManager = TimerManager()
    @State private var selectedDuration: TimeInterval = 60  // Default to 1 minute
    @State private var isPickerExpanded: Bool = false
    @State private var showingSoundPicker = false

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
                .tint(.green)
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
}
