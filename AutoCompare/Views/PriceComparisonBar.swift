import SwiftUI

struct PriceSheet: View {
    @Binding var prices: [PlatformPrice]
    var onSave: () -> Void

    private var lowest: PriceCalculator.LowestQuote? {
        PriceCalculator.lowestQuote(in: prices)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ForEach($prices) { $quote in
                    HStack(spacing: 12) {
                        Text(quote.platform.shortName)
                            .font(VercelTheme.body(.body, weight: .medium))
                            .foregroundStyle(VercelTheme.inkStrong)
                            .frame(width: 64, alignment: .leading)
                        TextField("0", text: $quote.priceText)
                            .keyboardType(.decimalPad)
                            .font(VercelTheme.mono(.title3, weight: .semibold))
                            .foregroundStyle(VercelTheme.ink)
                            .multilineTextAlignment(.trailing)
                        if lowest?.platform == quote.platform {
                            LowestPriceTag()
                        }
                    }
                    .padding(.horizontal, 20)
                    .frame(minHeight: 56)
                    .overlay(alignment: .bottom) { Hairline() }
                }

                Spacer()

                Button("儲存", action: onSave)
                    .buttonStyle(VercelPrimaryButtonStyle())
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
            }
            .background(VercelTheme.canvas)
            .navigationTitle("記價")
            .navigationBarTitleDisplayMode(.inline)
            .vercelScreenChrome()
        }
    }
}

extension PriceCalculator {
    static func display(_ value: Decimal) -> String {
        let number = NSDecimalNumber(decimal: value)
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 0
        return "¥" + (formatter.string(from: number) ?? "\(value)")
    }
}
