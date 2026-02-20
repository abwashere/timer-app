import SwiftUI
import AVFoundation
import AudioToolbox

struct SoundPickerView: View {
    @ObservedObject var timerManager: TimerManager
    @Environment(\.dismiss) private var dismiss
    @State private var audioPlayer: AVAudioPlayer?

    var body: some View {
        NavigationView {
            List {
                ForEach(AlarmSound.allCases) { sound in
                    HStack {
                        Text(sound.displayName)
                            .foregroundColor(.white)

                        Spacer()

                        if sound == timerManager.selectedSound {
                            Image(systemName: "checkmark")
                                .foregroundColor(.green)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        timerManager.selectedSound = sound
                        previewSound(sound)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Alarm Sound")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func previewSound(_ sound: AlarmSound) {
        guard sound != .silent else { return }

        // Try to play bundled sound file, fall back to system sound
        if let url = Bundle.main.url(forResource: sound.rawValue, withExtension: "caf") {
            do {
                audioPlayer = try AVAudioPlayer(contentsOf: url)
                audioPlayer?.play()
            } catch {
                // Sound file not bundled, use system sound for preview
                AudioServicesPlaySystemSound(sound.previewSoundID)
            }
        } else {
            // Sound file not bundled, use system sound for preview
            AudioServicesPlaySystemSound(sound.previewSoundID)
        }
    }
}
