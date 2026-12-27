import SwiftUI

enum VercelTheme {
    static let canvas = Color.white
    static let surface = Color(red: 250 / 255, green: 250 / 255, blue: 250 / 255)
    static let surfaceAlt = Color(red: 245 / 255, green: 245 / 255, blue: 245 / 255)
    static let hairline = Color(red: 234 / 255, green: 234 / 255, blue: 234 / 255)
    static let ink = Color.black
    static let inkStrong = Color(red: 23 / 255, green: 23 / 255, blue: 23 / 255)
    static let secondary = Color(red: 102 / 255, green: 102 / 255, blue: 102 / 255)
    /// #888888 is reserved for non-text marks; body copy uses `secondary` to keep WCAG AA contrast.
    static let muted = Color(red: 136 / 255, green: 136 / 255, blue: 136 / 255)
    static let blue = Color(red: 0, green: 112 / 255, blue: 243 / 255)
    static let badgeFill = Color(red: 236 / 255, green: 253 / 255, blue: 245 / 255)
    static let badgeText = Color(red: 21 / 255, green: 128 / 255, blue: 61 / 255)

    static let radius: CGFloat = 12
    static let controlHeight: CGFloat = 50
    static let minTouch: CGFloat = 44
    static let hairlineWidth: CGFloat = 0.5

    static func title(_ style: Font.TextStyle = .title2) -> Font {
        .system(style, design: .default).weight(.semibold)
    }

    static func body(_ style: Font.TextStyle = .body, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .default).weight(weight)
    }

    static func mono(_ style: Font.TextStyle = .body, weight: Font.Weight = .medium) -> Font {
        .system(style, design: .monospaced).weight(weight)
    }
}

extension View {
    func vercelScreenChrome() -> some View {
        self
            .preferredColorScheme(.light)
            .tint(VercelTheme.blue)
            .toolbarBackground(VercelTheme.canvas, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
    }

    func vercelHairlineCard() -> some View {
        self
            .background(VercelTheme.canvas)
            .overlay(
                RoundedRectangle(cornerRadius: VercelTheme.radius, style: .continuous)
                    .stroke(VercelTheme.hairline, lineWidth: 1)
            )
    }
}

struct VercelPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(VercelTheme.body(.headline, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: VercelTheme.controlHeight)
            .background(VercelTheme.ink, in: RoundedRectangle(cornerRadius: VercelTheme.radius, style: .continuous))
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

struct VercelSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(VercelTheme.body(.headline, weight: .semibold))
            .foregroundStyle(VercelTheme.inkStrong)
            .frame(maxWidth: .infinity, minHeight: VercelTheme.controlHeight)
            .background(VercelTheme.canvas, in: RoundedRectangle(cornerRadius: VercelTheme.radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: VercelTheme.radius, style: .continuous)
                    .stroke(VercelTheme.hairline, lineWidth: 1)
            )
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

struct LowestPriceTag: View {
    var body: some View {
        Text("最低")
            .font(VercelTheme.body(.caption, weight: .semibold))
            .foregroundStyle(VercelTheme.badgeText)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(VercelTheme.badgeFill, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
    }
}

struct Hairline: View {
    var body: some View {
        Rectangle()
            .fill(VercelTheme.hairline)
            .frame(height: VercelTheme.hairlineWidth)
    }
}
