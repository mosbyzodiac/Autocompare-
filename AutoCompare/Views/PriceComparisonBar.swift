import SwiftUI

struct PriceComparisonBar: View {
    @Binding var prices: [PlatformPrice]
    @Binding var isExpanded: Bool
    var onSave: () -> Void

    private var lowest: PriceCalculator.LowestQuote? {
        PriceCalculator.lowestQuote(in: prices)
    }

    private var spread: Decimal? {
        PriceCalculator.priceSpread(in: prices)
    }

    var body: some View {
        VStack(spacing: 12) {
            Button {
                withAnimation(.easeInOut(duration: 0.18)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(alignment: .center, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("價格紀錄")
                            .font(VercelTheme.body(.headline, weight: .semibold))
                            .foregroundStyle(VercelTheme.inkStrong)
                        if let lowest {
                            Text("\(lowest.platform.shortName)  \(PriceCalculator.display(lowest.amount))")
                                .font(VercelTheme.mono(.caption))
                                .foregroundStyle(VercelTheme.secondary)
                        } else {
                            Text("記下各平台價格後會標出最低價")
                                .font(VercelTheme.body(.caption))
                                .foregroundStyle(VercelTheme.secondary)
                        }
                    }
                    Spacer()
                    if lowest != nil {
                        LowestPriceBadge()
                    }
                    if let spread {
                        Text(PriceCalculator.display(spread))
                            .font(VercelTheme.mono(.caption))
                            .foregroundStyle(VercelTheme.secondary)
                    }
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.up")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(VercelTheme.secondary)
                }
                .frame(minHeight: VercelTheme.minTouch)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("priceBarToggle")

            if isExpanded {
                VStack(spacing: 0) {
                    ForEach($prices) { $quote in
                        HStack(spacing: 8) {
                            Text(quote.platform.shortName)
                                .font(VercelTheme.body(.subheadline, weight: .medium))
                                .foregroundStyle(VercelTheme.inkStrong)
                                .frame(width: 56, alignment: .leading)
                            TextField("價格", text: $quote.priceText)
                                .keyboardType(.decimalPad)
                                .font(VercelTheme.mono(.body))
                                .foregroundStyle(VercelTheme.inkStrong)
                                .padding(.horizontal, 8)
                                .frame(width: 84, height: VercelTheme.minTouch)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(VercelTheme.hairline, lineWidth: 1)
                                )
                            TextField("備註", text: $quote.note)
                                .font(VercelTheme.body(.subheadline))
                                .foregroundStyle(VercelTheme.inkStrong)
                                .padding(.horizontal, 8)
                                .frame(height: VercelTheme.minTouch)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(VercelTheme.hairline, lineWidth: 1)
                                )
                            if lowest?.platform == quote.platform {
                                LowestPriceBadge()
                            }
                        }
                        .padding(.vertical, 8)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(VercelTheme.hairline).frame(height: 1)
                        }
                    }

                    Button("儲存這次比價", action: onSave)
                        .buttonStyle(VercelPrimaryButtonStyle())
                        .padding(.top, 12)
                }
            }
        }
        .padding(14)
        .background(VercelTheme.canvas)
        .overlay(
            RoundedRectangle(cornerRadius: VercelTheme.radius, style: .continuous)
                .stroke(VercelTheme.hairline, lineWidth: 1)
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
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
