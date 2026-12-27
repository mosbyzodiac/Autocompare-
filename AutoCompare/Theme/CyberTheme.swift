import SwiftUI

enum CyberTheme {
    static let obsidian = Color(red: 7 / 255, green: 8 / 255, blue: 15 / 255)
    static let slate = Color(red: 16 / 255, green: 20 / 255, blue: 36 / 255)
    static let slateRaised = Color(red: 22 / 255, green: 27 / 255, blue: 48 / 255)
    static let cyan = Color(red: 0, green: 240 / 255, blue: 1)
    static let magenta = Color(red: 1, green: 46 / 255, blue: 136 / 255)
    static let lime = Color(red: 184 / 255, green: 1, blue: 0)
    static let amber = Color(red: 1, green: 184 / 255, blue: 0)
    static let textPrimary = Color(red: 244 / 255, green: 247 / 255, blue: 1)
    static let textSecondary = Color(red: 168 / 255, green: 180 / 255, blue: 204 / 255)
    static let hairline = Color.white.opacity(0.10)

    static let cardRadius: CGFloat = 18
    static let controlRadius: CGFloat = 14
    static let minTouch: CGFloat = 44
    static let spaceXS: CGFloat = 8
    static let spaceSM: CGFloat = 12
    static let spaceMD: CGFloat = 16
    static let spaceLG: CGFloat = 20
    static let spaceXL: CGFloat = 24

    static var neonBorder: LinearGradient {
        LinearGradient(
            colors: [cyan.opacity(0.85), magenta.opacity(0.55), cyan.opacity(0.35)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct CyberScreenBackground: View {
    var body: some View {
        ZStack {
            CyberTheme.obsidian
            RadialGradient(
                colors: [CyberTheme.cyan.opacity(0.10), .clear],
                center: .topTrailing,
                startRadius: 20,
                endRadius: 320
            )
            RadialGradient(
                colors: [CyberTheme.magenta.opacity(0.08), .clear],
                center: .bottomLeading,
                startRadius: 10,
                endRadius: 280
            )
        }
        .ignoresSafeArea()
    }
}

struct CyberCardModifier: ViewModifier {
    var glow: Color = CyberTheme.cyan

    func body(content: Content) -> some View {
        content
            .background(CyberTheme.slate, in: RoundedRectangle(cornerRadius: CyberTheme.cardRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: CyberTheme.cardRadius, style: .continuous)
                    .stroke(CyberTheme.neonBorder, lineWidth: 1)
            )
            .shadow(color: glow.opacity(0.16), radius: 12, y: 4)
    }
}

extension View {
    func cyberCard(glow: Color = CyberTheme.cyan) -> some View {
        modifier(CyberCardModifier(glow: glow))
    }

    func cyberScreenChrome() -> some View {
        self
            .preferredColorScheme(.dark)
            .tint(CyberTheme.cyan)
            .toolbarBackground(CyberTheme.obsidian, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

struct CyberCatAvatar: View {
    var size: CGFloat = 36

    var body: some View {
        Image("CyberCatAvatar")
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(Circle())
            .overlay(Circle().stroke(CyberTheme.cyan.opacity(0.85), lineWidth: 1.5))
            .shadow(color: CyberTheme.cyan.opacity(0.35), radius: 6)
            .accessibilityHidden(true)
    }
}

struct HUDCornerBrackets: View {
    var color: Color = CyberTheme.cyan
    var length: CGFloat = 18
    var inset: CGFloat = 8

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            Path { path in
                path.move(to: CGPoint(x: inset, y: inset + length))
                path.addLine(to: CGPoint(x: inset, y: inset))
                path.addLine(to: CGPoint(x: inset + length, y: inset))

                path.move(to: CGPoint(x: w - inset - length, y: inset))
                path.addLine(to: CGPoint(x: w - inset, y: inset))
                path.addLine(to: CGPoint(x: w - inset, y: inset + length))

                path.move(to: CGPoint(x: inset, y: h - inset - length))
                path.addLine(to: CGPoint(x: inset, y: h - inset))
                path.addLine(to: CGPoint(x: inset + length, y: h - inset))

                path.move(to: CGPoint(x: w - inset - length, y: h - inset))
                path.addLine(to: CGPoint(x: w - inset, y: h - inset))
                path.addLine(to: CGPoint(x: w - inset, y: h - inset - length))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 1.5, lineCap: .square))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct ScanlineShimmer: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var offset: CGFloat = -0.2

    var body: some View {
        GeometryReader { proxy in
            LinearGradient(
                colors: [.clear, CyberTheme.cyan.opacity(0.28), .clear],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 28)
            .offset(y: offset * proxy.size.height)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.linear(duration: 2.4).repeatForever(autoreverses: false)) {
                    offset = 1.1
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct CyberPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(CyberTheme.obsidian)
            .frame(maxWidth: .infinity, minHeight: CyberTheme.minTouch)
            .padding(.horizontal, 16)
            .background(
                LinearGradient(
                    colors: [CyberTheme.cyan, CyberTheme.cyan.opacity(0.78)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: CyberTheme.controlRadius, style: .continuous)
            )
            .opacity(configuration.isPressed ? 0.82 : 1)
            .shadow(color: CyberTheme.cyan.opacity(configuration.isPressed ? 0.12 : 0.28), radius: 10, y: 2)
    }
}

struct CyberOutlineButtonStyle: ButtonStyle {
    var accent: Color = CyberTheme.cyan

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(CyberTheme.textPrimary)
            .frame(maxWidth: .infinity, minHeight: CyberTheme.minTouch)
            .padding(.horizontal, 16)
            .background(CyberTheme.slateRaised, in: RoundedRectangle(cornerRadius: CyberTheme.controlRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: CyberTheme.controlRadius, style: .continuous)
                    .stroke(accent.opacity(0.85), lineWidth: 1)
            )
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

struct CyberTelemetryLabel: View {
    let text: String
    var color: Color = CyberTheme.cyan

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold).monospaced())
            .foregroundStyle(color)
            .tracking(0.8)
    }
}
