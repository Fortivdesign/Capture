import SwiftUI

enum Theme {
    static let background = Color(red: 0.992, green: 0.957, blue: 0.965)
    static let card = Color.white
    static let inkPrimary = Color(red: 0.10, green: 0.10, blue: 0.12)
    static let inkSecondary = Color(red: 0.45, green: 0.45, blue: 0.48)
    static let accent = Color(red: 0.953, green: 0.502, blue: 0.376)
    static let accentSoft = Color(red: 0.996, green: 0.886, blue: 0.835)
    static let sunshine = Color(red: 0.996, green: 0.831, blue: 0.408)
    static let sky = Color(red: 0.553, green: 0.745, blue: 0.910)
    static let mint = Color(red: 0.682, green: 0.851, blue: 0.741)
    static let lavender = Color(red: 0.776, green: 0.722, blue: 0.910)
    static let blush = Color(red: 0.969, green: 0.741, blue: 0.788)

    static let avatarPalette: [Color] = [Theme.accent, Theme.sunshine, Theme.sky, Theme.mint, Theme.lavender, Theme.blush]

    static func avatarColor(for seed: Int) -> Color {
        avatarPalette[abs(seed) % avatarPalette.count]
    }
}

extension Color {
    static let appBackground = Theme.background
    static let appAccent = Theme.accent
}

extension Font {
    static let displayLarge = Font.system(.largeTitle, design: .serif).weight(.semibold)
    static let displayMedium = Font.system(.title, design: .serif).weight(.semibold)
    static let displaySmall = Font.system(.title2, design: .serif).weight(.semibold)
    static let bodyEmphasized = Font.system(.body, design: .rounded).weight(.semibold)
    static let captionEmphasized = Font.system(.caption, design: .rounded).weight(.medium)
}

struct CardModifier: ViewModifier {
    var padding: CGFloat = 16
    var cornerRadius: CGFloat = 22

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Theme.card)
                    .shadow(color: Color.black.opacity(0.06), radius: 14, x: 0, y: 6)
            )
    }
}

extension View {
    func card(padding: CGFloat = 16, cornerRadius: CGFloat = 22) -> some View {
        modifier(CardModifier(padding: padding, cornerRadius: cornerRadius))
    }
}
