import SwiftUI

// MARK: - App Theme
// Single source of truth for colors, animations, and styling

enum AppTheme {

    // MARK: - Colors
    enum Colors {
        static let accent        = Color(hex: "2CC084")   // fresh green
        static let accentSoft    = Color(hex: "2CC084").opacity(0.12)
        static let background    = Color(hex: "F7F8FA")
        static let card          = Color.white
        static let success       = Color(hex: "34C759")
        static let warning       = Color(hex: "FF9F0A")
        static let destructive   = Color(hex: "FF3B30")
        static let textPrimary   = Color(hex: "1A1A2E")
        static let textSecondary = Color(hex: "8E8E93")
    }

    // MARK: - Animations
    enum Animation {
        /// Bouncy check-off spring
        static let checkSpring   = SwiftUI.Animation.spring(response: 0.35, dampingFraction: 0.5, blendDuration: 0)
        /// Card appear spring
        static let cardSpring    = SwiftUI.Animation.spring(response: 0.45, dampingFraction: 0.65, blendDuration: 0)
        /// Tab switch
        static let tabSwitch     = SwiftUI.Animation.spring(response: 0.3, dampingFraction: 0.7, blendDuration: 0)
        /// Sheet present
        static let sheetPresent  = SwiftUI.Animation.spring(response: 0.4, dampingFraction: 0.75, blendDuration: 0)
        /// Quick fade
        static let quickFade     = SwiftUI.Animation.easeInOut(duration: 0.18)
    }

    // MARK: - Corner Radii
    enum Radius {
        static let card: CGFloat   = 18
        static let button: CGFloat = 12
        static let chip: CGFloat   = 50
        static let icon: CGFloat   = 10
    }

    // MARK: - Shadows
    enum Shadow {
        static func card() -> some ViewModifier { CardShadow() }
    }
}

// MARK: - Card Shadow Modifier
struct CardShadow: ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
            .shadow(color: .black.opacity(0.03), radius: 2, x: 0, y: 1)
    }
}

// MARK: - Bouncy Button Style
struct BouncyButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.94

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .animation(AppTheme.Animation.checkSpring, value: configuration.isPressed)
    }
}

// MARK: - Shake Effect (for validation errors)
struct ShakeEffect: GeometryEffect {
    var amount: CGFloat = 8
    var shakesPerUnit: CGFloat = 3
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let translation = amount * sin(animatableData * .pi * shakesPerUnit)
        return ProjectionTransform(CGAffineTransform(translationX: translation, y: 0))
    }
}

// MARK: - Scale + Fade Transition
extension AnyTransition {
    static var scaleFade: AnyTransition {
        .asymmetric(
            insertion: .scale(scale: 0.85).combined(with: .opacity),
            removal: .scale(scale: 0.85).combined(with: .opacity)
        )
    }

    static var slideUp: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .bottom).combined(with: .opacity),
            removal: .move(edge: .bottom).combined(with: .opacity)
        )
    }
}

// MARK: - Color from Hex
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - View Extensions
extension View {
    func cardStyle() -> some View {
        self
            .background(AppTheme.Colors.card)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.card))
            .modifier(CardShadow())
    }

    func bouncyButton(scale: CGFloat = 0.94) -> some View {
        self.buttonStyle(BouncyButtonStyle(scale: scale))
    }
}
