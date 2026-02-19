import SwiftUI

struct ContentView: View {
    @StateObject private var timerManager = TimerManager()

    var body: some View {
        VStack {
            Spacer()

            // Large countdown display
            TimerDisplayView(timerManager: timerManager)

            Spacer()

            // Control buttons
            ControlsView(timerManager: timerManager)
                .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .preferredColorScheme(.dark)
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
