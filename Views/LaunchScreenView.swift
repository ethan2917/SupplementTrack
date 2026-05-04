import SwiftUI

// MARK: - Launch / Splash Screen
struct LaunchScreenView: View {
    @State private var iconScale: CGFloat   = 0.4
    @State private var iconOpacity: Double  = 0
    @State private var ringScale: CGFloat   = 0.6
    @State private var ringOpacity: Double  = 0
    @State private var textOpacity: Double  = 0
    @State private var textOffset: CGFloat  = 12
    @State private var pulseScale: CGFloat  = 1.0

    var body: some View {
        ZStack {
            // Background
            Color.white.ignoresSafeArea()

            VStack(spacing: 20) {
                // Icon stack
                ZStack {
                    // Outer pulse ring
                    Circle()
                        .stroke(AppTheme.Colors.accent.opacity(0.15), lineWidth: 2)
                        .frame(width: 110, height: 110)
                        .scaleEffect(pulseScale)
                        .opacity(ringOpacity)

                    // Inner ring
                    Circle()
                        .fill(AppTheme.Colors.accentSoft)
                        .frame(width: 90, height: 90)
                        .scaleEffect(ringScale)
                        .opacity(ringOpacity)

                    // Icon
                    Image(systemName: "pills.fill")
                        .font(.system(size: 38, weight: .medium))
                        .foregroundStyle(AppTheme.Colors.accent)
                        .scaleEffect(iconScale)
                        .opacity(iconOpacity)
                }

                // App name
                VStack(spacing: 4) {
                    Text("SupplementTrack")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                    Text("Your daily wellness stack")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                }
                .opacity(textOpacity)
                .offset(y: textOffset)
            }
        }
        .onAppear { animate() }
    }

    private func animate() {
        // Ring appears first
        withAnimation(AppTheme.Animation.cardSpring.delay(0.1)) {
            ringScale   = 1.0
            ringOpacity = 1.0
        }
        // Icon bounces in
        withAnimation(AppTheme.Animation.checkSpring.delay(0.25)) {
            iconScale   = 1.0
            iconOpacity = 1.0
        }
        // Text slides up
        withAnimation(AppTheme.Animation.sheetPresent.delay(0.4)) {
            textOpacity = 1.0
            textOffset  = 0
        }
        // Pulse ring breathes
        withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true).delay(0.6)) {
            pulseScale = 1.15
        }
    }
}

// MARK: - App Entry with Splash
struct RootView: View {
    @State private var showLaunch = true

    var body: some View {
        ZStack {
            ContentView()
                .opacity(showLaunch ? 0 : 1)

            if showLaunch {
                LaunchScreenView()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                withAnimation(AppTheme.Animation.quickFade) {
                    showLaunch = false
                }
            }
        }
    }
}
