import SwiftUI

enum VercelTheme {
    static let canvas = Color.white
    static let fill = Color(red: 245 / 255, green: 245 / 255, blue: 245 / 255)
    static let hairline = Color(red: 234 / 255, green: 234 / 255, blue: 234 / 255)
    static let ink = Color.black
    static let secondary = Color(red: 102 / 255, green: 102 / 255, blue: 102 / 255)
    static let lowestFill = Color(red: 236 / 255, green: 253 / 255, blue: 245 / 255)
    static let lowestInk = Color(red: 21 / 255, green: 128 / 255, blue: 61 / 255)

    static let radius: CGFloat = 10
    static let controlHeight: CGFloat = 48
    static let minTouch: CGFloat = 44
    static let hairlineWidth: CGFloat = 0.5
}

extension View {
    func vercelScreenChrome() -> some View {
        self
            .preferredColorScheme(.light)
            .tint(VercelTheme.ink)
            .toolbarBackground(VercelTheme.canvas, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
    }
}

struct VercelPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: VercelTheme.controlHeight)
            .background(VercelTheme.ink, in: RoundedRectangle(cornerRadius: VercelTheme.radius, style: .continuous))
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

struct LowestPriceTag: View {
    var body: some View {
        Text("最低")
            .font(.caption.weight(.semibold))
            .foregroundStyle(VercelTheme.lowestInk)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(VercelTheme.lowestFill, in: RoundedRectangle(cornerRadius: VercelTheme.radius, style: .continuous))
    }
}

struct Hairline: View {
    var body: some View {
        Rectangle()
            .fill(VercelTheme.hairline)
            .frame(height: VercelTheme.hairlineWidth)
    }
}
