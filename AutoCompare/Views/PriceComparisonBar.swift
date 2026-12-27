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
                    CyberCatAvatar(size: 34)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("全網比價 HUD 條")
                            .font(.headline)
                            .foregroundStyle(CyberTheme.textPrimary)
                            .lineLimit(1)
                        if let lowest {
                            HStack(spacing: 8) {
                                Text("全網最低價")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(CyberTheme.obsidian)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(CyberTheme.lime, in: Capsule())
                                    .shadow(color: CyberTheme.lime.opacity(0.45), radius: 8)
                                Text("\(lowest.platform.shortName) \(PriceCalculator.display(lowest.amount))")
                                    .font(.caption.weight(.semibold).monospacedDigit())
                                    .foregroundStyle(CyberTheme.lime)
                                    .lineLimit(1)
                                if let spread {
                                    Text("價差 \(PriceCalculator.display(spread))")
                                        .font(.caption.weight(.semibold).monospacedDigit())
                                        .foregroundStyle(CyberTheme.amber)
                                        .lineLimit(1)
                                }
                            }
                        } else {
                            Text("記下各平台看到的價格，自動標出最低價")
                                .font(.caption)
                                .foregroundStyle(CyberTheme.textSecondary)
                        }
                    }
                    Spacer(minLength: 8)
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.up")
                        .foregroundStyle(CyberTheme.cyan)
                }
                .frame(minHeight: CyberTheme.minTouch)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("priceBarToggle")
            .accessibilityLabel(isExpanded ? "收合全網比價 HUD 條" : "展開全網比價 HUD 條")

            if isExpanded {
                VStack(spacing: 8) {
                    ForEach($prices) { $quote in
                        HStack(spacing: 8) {
                            Text(quote.platform.shortName)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(quote.platform.neonAccent)
                                .frame(width: 58, alignment: .leading)
                            TextField("價格", text: $quote.priceText)
                                .keyboardType(.decimalPad)
                                .font(.body.monospacedDigit())
                                .foregroundStyle(CyberTheme.textPrimary)
                                .padding(.horizontal, 8)
                                .frame(width: 88, height: CyberTheme.minTouch)
                                .background(CyberTheme.obsidian, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(CyberTheme.cyan.opacity(0.35), lineWidth: 1)
                                )
                            TextField("備註", text: $quote.note)
                                .foregroundStyle(CyberTheme.textPrimary)
                                .padding(.horizontal, 8)
                                .frame(height: CyberTheme.minTouch)
                                .background(CyberTheme.obsidian, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(CyberTheme.hairline, lineWidth: 1)
                                )
                            if lowest?.platform == quote.platform {
                                Text("最低")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(CyberTheme.obsidian)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 3)
                                    .background(CyberTheme.lime, in: Capsule())
                            }
                        }
                    }

                    Button("儲存這次比價", action: onSave)
                        .buttonStyle(CyberPrimaryButtonStyle())
                }
            }
        }
        .padding(14)
        .background(CyberTheme.slate, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(lowest == nil ? CyberTheme.cyan.opacity(0.35) : CyberTheme.lime.opacity(0.7), lineWidth: 1)
        )
        .shadow(color: (lowest == nil ? CyberTheme.cyan : CyberTheme.lime).opacity(0.18), radius: 12, y: 2)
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
