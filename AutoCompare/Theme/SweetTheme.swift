import SwiftUI

enum SweetTheme {
    static let canvasTop = Color(red: 1, green: 247 / 255, blue: 250 / 255)
    static let canvasMid = Color(red: 1, green: 253 / 255, blue: 242 / 255)
    static let canvasBottom = Color(red: 248 / 255, green: 242 / 255, blue: 1)
    static let marshmallow = Color.white
    static let hairline = Color(red: 1, green: 214 / 255, blue: 231 / 255)
    static let strawberry = Color(red: 1, green: 114 / 255, blue: 166 / 255)
    static let strawberrySoft = Color(red: 1, green: 148 / 255, blue: 188 / 255)
    /// Deeper strawberry used only where white label text must meet WCAG AA.
    static let strawberryDeep = Color(red: 214 / 255, green: 51 / 255, blue: 108 / 255)
    static let strawberryDeepSoft = Color(red: 201 / 255, green: 42 / 255, blue: 98 / 255)
    static let butter = Color(red: 1, green: 227 / 255, blue: 130 / 255)
    static let butterSoft = Color(red: 1, green: 243 / 255, blue: 196 / 255)
    static let lilac = Color(red: 215 / 255, green: 185 / 255, blue: 1)
    static let lilacSoft = Color(red: 243 / 255, green: 234 / 255, blue: 1)
    static let matcha = Color(red: 76 / 255, green: 195 / 255, blue: 147 / 255)
    static let matchaSoft = Color(red: 229 / 255, green: 250 / 255, blue: 241 / 255)
    static let cocoa = Color(red: 74 / 255, green: 46 / 255, blue: 53 / 255)
    static let taupe = Color(red: 140 / 255, green: 103 / 255, blue: 112 / 255)
    static let shadowPink = Color(red: 1, green: 133 / 255, blue: 179 / 255)

    static let cardRadius: CGFloat = 24
    static let pillHeight: CGFloat = 48
    static let minTouch: CGFloat = 44

    static var canvasGradient: LinearGradient {
        LinearGradient(
            colors: [canvasTop, canvasMid, canvasBottom],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static var strawberryGradient: LinearGradient {
        LinearGradient(
            colors: [strawberryDeep, strawberryDeepSoft],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static func rounded(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .rounded).weight(weight)
    }
}

struct SweetCanvasBackground: View {
    var body: some View {
        SweetTheme.canvasGradient
            .ignoresSafeArea()
    }
}

struct SweetCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(SweetTheme.marshmallow, in: RoundedRectangle(cornerRadius: SweetTheme.cardRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SweetTheme.cardRadius, style: .continuous)
                    .stroke(SweetTheme.hairline, lineWidth: 1)
            )
            .shadow(color: SweetTheme.shadowPink.opacity(0.12), radius: 14, y: 6)
    }
}

extension View {
    func sweetCard() -> some View {
        modifier(SweetCardModifier())
    }

    func sweetScreenChrome() -> some View {
        self
            .preferredColorScheme(.light)
            .tint(SweetTheme.strawberry)
            .toolbarBackground(SweetTheme.canvasTop, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
    }
}

struct CatMascotAvatar: View {
    var size: CGFloat = 40

    var body: some View {
        Image("CatMascotAvatar")
            .interpolation(.none)
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(Circle())
            .overlay(Circle().stroke(SweetTheme.hairline, lineWidth: 2))
            .shadow(color: SweetTheme.shadowPink.opacity(0.18), radius: 6, y: 2)
            .accessibilityHidden(true)
    }
}

struct SweetPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(SweetTheme.rounded(.headline, weight: .bold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: SweetTheme.pillHeight)
            .padding(.horizontal, 16)
            .background(SweetTheme.strawberryGradient, in: Capsule())
            .shadow(color: SweetTheme.shadowPink.opacity(configuration.isPressed ? 0.10 : 0.22), radius: 10, y: 4)
            .opacity(configuration.isPressed ? 0.88 : 1)
    }
}

struct SweetSecondaryButtonStyle: ButtonStyle {
    var fill: Color = SweetTheme.marshmallow

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(SweetTheme.rounded(.headline, weight: .bold))
            .foregroundStyle(SweetTheme.cocoa)
            .frame(maxWidth: .infinity, minHeight: SweetTheme.pillHeight)
            .padding(.horizontal, 16)
            .background(fill, in: Capsule())
            .overlay(Capsule().stroke(SweetTheme.hairline, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.86 : 1)
    }
}
