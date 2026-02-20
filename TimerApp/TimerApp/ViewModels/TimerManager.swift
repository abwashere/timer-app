import Foundation
import Combine
import SwiftUI

class TimerManager: ObservableObject {
    @Published var state: TimerState = .idle
    @Published var remainingTime: TimeInterval = 0
    @AppStorage("selectedAlarmSound") var selectedSoundRawValue: String = AlarmSound.chime.rawValue

    private var endDate: Date?
    private var pausedTime: TimeInterval?
    private var timer: AnyCancellable?
    private(set) var totalDuration: TimeInterval = 0

    var selectedSound: AlarmSound {
        get { AlarmSound(rawValue: selectedSoundRawValue) ?? .chime }
        set { selectedSoundRawValue = newValue.rawValue }
    }

    var progress: Double {
        guard totalDuration > 0 else { return 0 }
        return remainingTime / totalDuration
    }

    // Start a new timer with the specified duration
    func start(duration: TimeInterval) {
        totalDuration = duration
        endDate = Date().addingTimeInterval(duration)
        state = .running
        pausedTime = nil

        // Use Timer.publish() at 0.1 second intervals for smooth UI updates
        timer = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateRemainingTime()
            }

        // Schedule notification for timer completion
        Task {
            await NotificationService.shared.requestAuthorization()
            NotificationService.shared.scheduleTimerNotification(fireIn: duration, sound: selectedSound)
        }
    }

    // Pause the current timer
    func pause() {
        guard state == .running, let endDate = endDate else { return }

        pausedTime = endDate.timeIntervalSinceNow
        timer?.cancel()
        timer = nil
        state = .paused

        // Cancel notification when pausing
        NotificationService.shared.cancelTimerNotification()
    }

    // Resume a paused timer
    func resume() {
        guard state == .paused, let pausedTime = pausedTime else { return }

        // Reschedule notification with remaining time (before clearing pausedTime)
        NotificationService.shared.scheduleTimerNotification(fireIn: pausedTime, sound: selectedSound)

        endDate = Date().addingTimeInterval(pausedTime)
        state = .running

        timer = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateRemainingTime()
            }
    }

    // Stop the timer and reset to idle state
    func stop() {
        // Cancel notification when stopping
        NotificationService.shared.cancelTimerNotification()

        timer?.cancel()
        timer = nil
        endDate = nil
        pausedTime = nil
        totalDuration = 0
        state = .idle
        remainingTime = 0
    }

    // Update the remaining time using date-based calculation
    private func updateRemainingTime() {
        guard let endDate = endDate else {
            remainingTime = 0
            return
        }

        // CRITICAL: Use date-based calculation to prevent drift
        remainingTime = max(0, endDate.timeIntervalSinceNow)

        // Handle completion
        if remainingTime == 0 {
            timer?.cancel()
            timer = nil
            state = .idle
        }
    }
}
