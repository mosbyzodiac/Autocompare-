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
        VStack(spacing: 10) {
            Button {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(alignment: .center, spacing: 10) {
                    CatMascotAvatar(size: 36)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("甜甜比價小卡")
                            .font(SweetTheme.rounded(.headline, weight: .bold))
                            .foregroundStyle(SweetTheme.cocoa)
                        if let lowest {
                            HStack(spacing: 8) {
                                Text("最甜最低價 ✨")
                                    .font(SweetTheme.rounded(.caption2, weight: .bold))
                                    .foregroundStyle(SweetTheme.cocoa)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(SweetTheme.matchaSoft, in: Capsule())
                                    .overlay(Capsule().stroke(SweetTheme.matcha.opacity(0.45), lineWidth: 1))
                                Text("\(lowest.platform.shortName) \(PriceCalculator.display(lowest.amount))")
                                    .font(SweetTheme.rounded(.caption, weight: .bold))
                                    .foregroundStyle(SweetTheme.cocoa)
                                    .monospacedDigit()
                                if let spread {
                                    Text("價差 \(PriceCalculator.display(spread))")
                                        .font(SweetTheme.rounded(.caption, weight: .bold))
                                        .foregroundStyle(SweetTheme.cocoa)
                                        .monospacedDigit()
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(SweetTheme.butterSoft, in: Capsule())
                                }
                            }
                        } else {
                            Text("記下各平台看到的價格，自動標出最甜價")
                                .font(SweetTheme.rounded(.caption, weight: .medium))
                                .foregroundStyle(SweetTheme.taupe)
                        }
                    }
                    Spacer(minLength: 8)
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.up")
                        .foregroundStyle(SweetTheme.strawberryDeep)
                }
                .frame(minHeight: SweetTheme.pillHeight)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("priceBarToggle")
            .accessibilityLabel(isExpanded ? "收合甜甜比價小卡" : "展開甜甜比價小卡")

            if isExpanded {
                VStack(spacing: 8) {
                    ForEach($prices) { $quote in
                        HStack(spacing: 8) {
                            Text(quote.platform.shortName)
                                .font(SweetTheme.rounded(.subheadline, weight: .bold))
                                .foregroundStyle(SweetTheme.cocoa)
                                .frame(width: 58, alignment: .leading)
                            TextField("價格", text: $quote.priceText)
                                .keyboardType(.decimalPad)
                                .font(SweetTheme.rounded(.body, weight: .semibold))
                                .monospacedDigit()
                                .foregroundStyle(SweetTheme.cocoa)
                                .padding(.horizontal, 8)
                                .frame(width: 88, height: SweetTheme.minTouch)
                                .background(SweetTheme.canvasTop, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            TextField("備註", text: $quote.note)
                                .font(SweetTheme.rounded(.body, weight: .medium))
                                .foregroundStyle(SweetTheme.cocoa)
                                .padding(.horizontal, 8)
                                .frame(height: SweetTheme.minTouch)
                                .background(SweetTheme.lilacSoft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            if lowest?.platform == quote.platform {
                                Text("最甜")
                                    .font(SweetTheme.rounded(.caption2, weight: .bold))
                                    .foregroundStyle(SweetTheme.cocoa)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 4)
                                    .background(SweetTheme.matchaSoft, in: Capsule())
                            }
                        }
                    }

                    Button("儲存這次比價", action: onSave)
                        .buttonStyle(SweetPrimaryButtonStyle())
                }
            }
        }
        .padding(14)
        .background(SweetTheme.marshmallow, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(lowest == nil ? SweetTheme.hairline : SweetTheme.matcha.opacity(0.45), lineWidth: 1)
        )
        .shadow(color: SweetTheme.shadowPink.opacity(0.12), radius: 12, y: 4)
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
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
