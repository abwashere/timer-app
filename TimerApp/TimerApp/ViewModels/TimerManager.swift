import Foundation
import Combine
import SwiftUI
import AudioToolbox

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

    // Stop the timer and show restart/quit options
    func stop() {
        // Cancel notification when stopping
        NotificationService.shared.cancelTimerNotification()

        timer?.cancel()
        timer = nil
        endDate = nil
        pausedTime = nil
        // Keep totalDuration and remainingTime for display
        state = .completed
    }

    // Update the remaining time using date-based calculation
    private func updateRemainingTime() {
        guard let endDate = endDate else {
            remainingTime = 0
            return
        }

        // CRITICAL: Use date-based calculation to prevent drift
        remainingTime = max(0, endDate.timeIntervalSinceNow)

        // Handle completion - go to completed state (not idle)
        if remainingTime == 0 {
            timer?.cancel()
            timer = nil
            state = .completed

            // Play alarm sound directly (for foreground)
            playAlarmSound()
        }
    }

    // Restart timer with the same duration
    func restart() {
        guard totalDuration > 0 else { return }
        start(duration: totalDuration)
    }

    // Quit from completed/stopped state back to idle
    func quit() {
        NotificationService.shared.cancelTimerNotification()
        timer?.cancel()
        timer = nil
        endDate = nil
        pausedTime = nil
        totalDuration = 0
        remainingTime = 0
        state = .idle
    }

    // Play alarm sound when timer completes (foreground) - plays 3 times
    private func playAlarmSound() {
        guard selectedSound != .silent else { return }
        let soundID = selectedSound.previewSoundID

        // Play sound 3 times with delays
        AudioServicesPlaySystemSound(soundID)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            AudioServicesPlaySystemSound(soundID)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            AudioServicesPlaySystemSound(soundID)
        }
    }
}
