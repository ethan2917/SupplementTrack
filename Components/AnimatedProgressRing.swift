import SwiftUI

// MARK: - Animated Progress Ring
// Enhanced version of ProgressRingView with entrance animation
struct AnimatedProgressRing: View {
    let progress: Double
    let taken: Int
    let total: Int
    var size: CGFloat = 84
    var lineWidth: CGFloat = 7

    @State private var animatedProgress: Double = 0
    @State private var scale: CGFloat = 0.7
    @State private var opacity: Double = 0

    private var isComplete: Bool { taken >= total && total > 0 }
    private var ringColor: Color { isComplete ? AppTheme.Colors.success : AppTheme.Colors.accent }

    var body: some View {
        ZStack {
            // Track
            Circle()
                .stroke(Color(.systemGray5), lineWidth: lineWidth)

            // Progress arc
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(ringColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))

            // Centre
            VStack(spacing: 0) {
                Text("\(taken)")
                    .font(.system(size: size * 0.27, weight: .bold, design: .rounded))
                    .foregroundStyle(isComplete ? AppTheme.Colors.success : AppTheme.Colors.textPrimary)
                    .contentTransition(.numericText())
                Text("of \(total)")
                    .font(.system(size: size * 0.16, weight: .medium))
                    .foregroundStyle(AppTheme.Colors.textSecondary)
            }

            // Completion burst
            if isComplete {
                Circle()
                    .stroke(AppTheme.Colors.success.opacity(0.2), lineWidth: 2)
                    .frame(width: size + 10, height: size + 10)
                    .scaleEffect(isComplete ? 1.0 : 0.8)
                    .opacity(isComplete ? 1.0 : 0.0)
                    .animation(AppTheme.Animation.checkSpring, value: isComplete)
            }
        }
        .frame(width: size, height: size)
        .scaleEffect(scale)
        .opacity(opacity)
        .onAppear {
            withAnimation(AppTheme.Animation.cardSpring.delay(0.1)) {
                scale   = 1.0
                opacity = 1.0
            }
            withAnimation(AppTheme.Animation.sheetPresent.delay(0.2)) {
                animatedProgress = progress
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(AppTheme.Animation.cardSpring) {
                animatedProgress = newValue
            }
        }
    }
}
