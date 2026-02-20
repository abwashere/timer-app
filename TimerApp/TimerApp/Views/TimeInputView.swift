import SwiftUI

struct TimeInputView: View {
    @Binding var duration: TimeInterval
    @Binding var isPickerExpanded: Bool

    // Preset durations in seconds
    private let presets: [(label: String, duration: TimeInterval)] = [
        ("1m", 60),
        ("5m", 300),
        ("10m", 600),
        ("30m", 1800),
        ("60m", 3600)
    ]

    var body: some View {
        VStack(spacing: 24) {
            // Section header
            Text("SELECT DURATION")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.gray)
                .tracking(1.5)

            // Preset buttons
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(presets, id: \.label) { preset in
                        Button(action: {
                            duration = preset.duration
                            isPickerExpanded = false
                        }) {
                            Text(preset.label)
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(duration == preset.duration ? .black : .white)
                                .frame(width: 70, height: 50)
                                .background(
                                    duration == preset.duration ?
                                    Color.white : Color.gray.opacity(0.2)
                                )
                                .cornerRadius(12)
                        }
                    }
                }
                .padding(.horizontal, 24)
            }

            // Custom picker section
            VStack(spacing: 12) {
                Button(action: {
                    isPickerExpanded.toggle()
                }) {
                    HStack {
                        Text("Custom Time")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                        Spacer()
                        Image(systemName: isPickerExpanded ? "chevron.up" : "chevron.down")
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 24)
                }

                if isPickerExpanded {
                    // Use DatePicker in countdown timer mode
                    // DatePicker expects a Date, but in countDownTimer mode it represents a duration
                    // We need to convert our TimeInterval to/from Date
                    DatePicker(
                        "Duration",
                        selection: Binding(
                            get: {
                                // Convert duration (seconds) to Date for picker
                                Date(timeIntervalSinceReferenceDate: duration)
                            },
                            set: { newDate in
                                // Extract duration from the Date
                                duration = newDate.timeIntervalSinceReferenceDate
                            }
                        ),
                        displayedComponents: [.hourAndMinute]
                    )
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .colorScheme(.dark)
                    .padding(.horizontal, 24)
                }
            }
        }
        .padding(.vertical, 20)
    }
}

// MARK: - Previews

#Preview("Default") {
    TimeInputView(
        duration: .constant(60),
        isPickerExpanded: .constant(false)
    )
    .preferredColorScheme(.dark)
    .background(Color.black)
}

#Preview("With Picker Expanded") {
    TimeInputView(
        duration: .constant(300),
        isPickerExpanded: .constant(true)
    )
    .preferredColorScheme(.dark)
    .background(Color.black)
}

#Preview("30 Min Selected") {
    TimeInputView(
        duration: .constant(1800),
        isPickerExpanded: .constant(false)
    )
    .preferredColorScheme(.dark)
    .background(Color.black)
}
