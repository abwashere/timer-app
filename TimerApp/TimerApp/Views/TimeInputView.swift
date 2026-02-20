import SwiftUI

struct TimeInputView: View {
    @Binding var duration: TimeInterval
    @Binding var isPickerExpanded: Bool

    // Computed properties for hours and minutes from duration
    private var selectedHours: Int {
        Int(duration) / 3600
    }

    private var selectedMinutes: Int {
        (Int(duration) % 3600) / 60
    }

    // Preset durations in seconds
    private let presets: [(label: String, duration: TimeInterval)] = [
        ("1m", 60),
        ("2m", 120),
        ("5m", 300),
        ("10m", 600)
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
                    HStack(spacing: 0) {
                        // Hours picker
                        Picker("Hours", selection: Binding(
                            get: { selectedHours },
                            set: { newHours in
                                duration = TimeInterval(newHours * 3600 + selectedMinutes * 60)
                            }
                        )) {
                            ForEach(0..<24, id: \.self) { hour in
                                Text("\(hour)").tag(hour)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 80)

                        Text("h")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.gray)

                        // Minutes picker
                        Picker("Minutes", selection: Binding(
                            get: { selectedMinutes },
                            set: { newMinutes in
                                duration = TimeInterval(selectedHours * 3600 + newMinutes * 60)
                            }
                        )) {
                            ForEach(0..<60, id: \.self) { minute in
                                Text("\(minute)").tag(minute)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 80)

                        Text("min")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.gray)
                    }
                    .frame(height: 150)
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

#Preview("10 Min Selected") {
    TimeInputView(
        duration: .constant(600),
        isPickerExpanded: .constant(false)
    )
    .preferredColorScheme(.dark)
    .background(Color.black)
}
