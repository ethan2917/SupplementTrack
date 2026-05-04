import SwiftUI

// MARK: - Animated Checkbox
// Drop-in replacement for the checkbox in SupplementRowView
struct AnimatedCheckbox: View {
    let isTaken: Bool
    let onToggle: () -> Void

    @State private var bounceScale: CGFloat = 1.0
    @State private var checkmarkScale: CGFloat = 0.0
    @State private var checkmarkOpacity: Double = 0.0

    var body: some View {
        Button(action: {
            triggerAnimation()
            onToggle()
        }) {
            ZStack {
                // Background circle
                Circle()
                    .fill(isTaken ? AppTheme.Colors.success : Color.clear)
                    .frame(width: 28, height: 28)

                // Border circle
                Circle()
                    .strokeBorder(
                        isTaken ? AppTheme.Colors.success : AppTheme.Colors.accent,
                        lineWidth: 2
                    )
                    .frame(width: 28, height: 28)

                // Checkmark
                if isTaken {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .scaleEffect(checkmarkScale)
                        .opacity(checkmarkOpacity)
                }
            }
            .scaleEffect(bounceScale)
        }
        .buttonStyle(.plain)
        .onChange(of: isTaken) { _, newValue in
            if newValue {
                withAnimation(AppTheme.Animation.checkSpring) {
                    checkmarkScale   = 1.0
                    checkmarkOpacity = 1.0
                }
            } else {
                checkmarkScale   = 0.0
                checkmarkOpacity = 0.0
            }
        }
        .onAppear {
            if isTaken {
                checkmarkScale   = 1.0
                checkmarkOpacity = 1.0
            }
        }
        .sensoryFeedback(.success, trigger: isTaken)
    }

    private func triggerAnimation() {
        withAnimation(AppTheme.Animation.checkSpring) {
            bounceScale = 1.3
        }
        withAnimation(AppTheme.Animation.checkSpring.delay(0.1)) {
            bounceScale = 1.0
        }
    }
}
