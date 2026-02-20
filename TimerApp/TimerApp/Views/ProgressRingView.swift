import SwiftUI

struct ProgressRingView: View {
    let progress: Double  // 0.0 to 1.0, where 1.0 is full circle
    var lineWidth: CGFloat = 8
    var trackColor: Color = Color.gray.opacity(0.3)
    var progressColor: Color = .green

    var body: some View {
        ZStack {
            // Background track (full circle)
            Circle()
                .stroke(trackColor, lineWidth: lineWidth)

            // Progress arc (shrinks as time decreases)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    progressColor,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))  // Start at 12 o'clock
                .animation(.linear(duration: 0.1), value: progress)
        }
    }
}

#Preview("Full") {
    ProgressRingView(progress: 1.0)
        .frame(width: 200, height: 200)
        .preferredColorScheme(.dark)
}

#Preview("Half") {
    ProgressRingView(progress: 0.5)
        .frame(width: 200, height: 200)
        .preferredColorScheme(.dark)
}

#Preview("Quarter") {
    ProgressRingView(progress: 0.25)
        .frame(width: 200, height: 200)
        .preferredColorScheme(.dark)
}
