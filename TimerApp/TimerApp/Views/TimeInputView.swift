import SwiftUI

struct TimeInputView: View {
    @Binding var duration: TimeInterval
    @Binding var isPickerExpanded: Bool

    // Computed properties for minutes and seconds from duration
    private var selectedMinutes: Int {
        Int(duration) / 60
    }

    private var selectedSeconds: Int {
        Int(duration) % 60
    }

    // Dynamic color based on duration
    private var durationColor: Color {
        let minutes = duration / 60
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

    // Preset durations in seconds
    private let presets: [(label: String, duration: TimeInterval)] = [
        ("30s", 30),
        ("1m", 60),
        ("2m", 120),
        ("5m", 300),
        ("10m", 600),
        ("15m", 900)
    ]

    var body: some View {
        VStack(spacing: 40) {
            // Main time picker - always visible
            VStack(spacing: 4) {
                Text("DURATION")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
                    .tracking(1.5)

                VStack(spacing: 4) {
                    ZStack {
                        // Pickers with dimmed colors
                        HStack(spacing: 0) {
                            // Minutes picker
                            Picker("Minutes", selection: Binding(
                                get: { selectedMinutes },
                                set: { newMinutes in
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        duration = TimeInterval(newMinutes * 60 + selectedSeconds)
                                    }
                                }
                            )) {
                                ForEach(0..<60, id: \.self) { minute in
                                    Text(String(format: "%02d", minute))
                                        .font(.system(size: 48, weight: .light))
                                        .foregroundColor(durationColor.opacity(0.5))
                                        .tag(minute)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(width: 100, height: 180)

                            Spacer().frame(width: 20)

                            // Seconds picker
                            Picker("Seconds", selection: Binding(
                                get: { selectedSeconds },
                                set: { newSeconds in
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        duration = TimeInterval(selectedMinutes * 60 + newSeconds)
                                    }
                                }
                            )) {
                                ForEach(0..<60, id: \.self) { second in
                                    Text(String(format: "%02d", second))
                                        .font(.system(size: 48, weight: .light))
                                        .foregroundColor(durationColor.opacity(0.5))
                                        .tag(second)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(width: 100, height: 180)
                        }

                        // Bright overlay for selected value
                        HStack(spacing: 0) {
                            Text(String(format: "%02d", selectedMinutes))
                                .font(.system(size: 56, weight: .light))
                                .foregroundColor(durationColor)
                                .frame(width: 100)

                            Text(":")
                                .font(.system(size: 56, weight: .light))
                                .foregroundColor(durationColor)

                            Text(String(format: "%02d", selectedSeconds))
                                .font(.system(size: 56, weight: .light))
                                .foregroundColor(durationColor)
                                .frame(width: 100)
                        }
                        .allowsHitTesting(false)
                    }

                    // Labels below the pickers
                    HStack(spacing: 0) {
                        Text("min")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.gray)
                            .frame(width: 100)

                        Spacer().frame(width: 20)

                        Text("sec")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.gray)
                            .frame(width: 100)
                    }
                }
                .animation(.easeInOut(duration: 0.4), value: durationColor)
            }

            // Preset buttons in 2 rows
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    ForEach(presets.prefix(3), id: \.label) { preset in
                        presetButton(preset)
                    }
                }
                HStack(spacing: 12) {
                    ForEach(presets.suffix(3), id: \.label) { preset in
                        presetButton(preset)
                    }
                }
            }
            .padding(.horizontal, 24)
        }
    }

    // Preset button component
    private func presetButton(_ preset: (label: String, duration: TimeInterval)) -> some View {
        let isSelected = duration == preset.duration

        return Button(action: {
            withAnimation(.easeInOut(duration: 0.3)) {
                duration = preset.duration
            }
            isPickerExpanded = false
        }) {
            Text(preset.label)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(isSelected ? .black : .white)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? durationColor : Color.white.opacity(0.1))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(
                            isSelected ? Color.clear : Color.white.opacity(0.2),
                            lineWidth: 1
                        )
                )
        }
        .animation(.easeInOut(duration: 0.3), value: durationColor)
    }
}

// MARK: - Previews

#Preview("30 Seconds") {
    TimeInputView(
        duration: .constant(30),
        isPickerExpanded: .constant(false)
    )
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.black)
    .preferredColorScheme(.dark)
}

#Preview("5 Minutes") {
    TimeInputView(
        duration: .constant(300),
        isPickerExpanded: .constant(false)
    )
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.black)
    .preferredColorScheme(.dark)
}

#Preview("15 Minutes") {
    TimeInputView(
        duration: .constant(900),
        isPickerExpanded: .constant(false)
    )
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.black)
    .preferredColorScheme(.dark)
}
