import SwiftUI

// MARK: - Progress Ring Component
struct ProgressRingView: View {
    let progress: Double   // 0.0 – 1.0
    let taken: Int
    let total: Int
    var size: CGFloat = 80
    var lineWidth: CGFloat = 7

    private var isComplete: Bool { taken >= total && total > 0 }

    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Color(.systemGray5), lineWidth: lineWidth)

            // Progress ring
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    isComplete ? Color.green : Color.accentColor,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.6), value: progress)

            // Centre label
            VStack(spacing: 0) {
                Text("\(taken)")
                    .font(.system(size: size * 0.28, weight: .bold, design: .rounded))
                    .foregroundStyle(isComplete ? .green : .primary)
                Text("of \(total)")
                    .font(.system(size: size * 0.16, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: size, height: size)
    }
}
