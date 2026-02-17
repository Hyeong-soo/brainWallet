import SwiftUI

// MARK: - BrainWallet Dark Design System

enum BW {
    // Backgrounds
    static let bg = Color(red: 0.043, green: 0.043, blue: 0.055)            // #0B0B0E
    static let card = Color(red: 0.086, green: 0.086, blue: 0.102)          // #16161A
    static let elevated = Color(red: 0.102, green: 0.102, blue: 0.118)      // #1A1A1E
    static let border = Color(red: 0.165, green: 0.165, blue: 0.180)        // #2A2A2E

    // Text
    static let textPrimary = Color(red: 0.980, green: 0.980, blue: 0.976)   // #FAFAF9
    static let textSecondary = Color(red: 0.631, green: 0.631, blue: 0.667) // #A1A1AA
    static let textMuted = Color(red: 0.443, green: 0.443, blue: 0.478)     // #71717A
    static let textDim = Color(red: 0.322, green: 0.322, blue: 0.357)       // #52525B

    // Accent
    static let accent = Color(red: 0.388, green: 0.400, blue: 0.945)        // #6366F1
    static let accentLight = Color(red: 0.506, green: 0.549, blue: 0.973)   // #818CF8
    static let accentDark = Color(red: 0.310, green: 0.275, blue: 0.898)    // #4F46E5

    // Semantic
    static let success = Color(red: 0.290, green: 0.871, blue: 0.502)       // #4ADE80
    static let warning = Color(red: 0.984, green: 0.749, blue: 0.141)       // #FBBF24

    // Gradients
    static let accentGradient = LinearGradient(
        colors: [accent, accentDark],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    static let tabFade = LinearGradient(
        colors: [bg.opacity(0), bg],
        startPoint: .top, endPoint: .bottom
    )
}

// MARK: - Reusable Button Style

struct BWPrimaryButtonStyle: ButtonStyle {
    var disabled = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .bold, design: .default))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(disabled ? BW.textDim : BW.accent)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .shadow(color: disabled ? .clear : BW.accent.opacity(0.3), radius: 12, y: 4)
    }
}

// MARK: - Card Modifier

struct BWCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(BW.card)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(BW.border, lineWidth: 1)
            )
    }
}

extension View {
    func bwCard() -> some View {
        modifier(BWCardModifier())
    }
}
