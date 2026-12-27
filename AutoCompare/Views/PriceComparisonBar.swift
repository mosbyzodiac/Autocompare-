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
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("全網比價條")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        if let lowest {
                            Text("全網最低價 \(lowest.platform.shortName) \(PriceCalculator.display(lowest.amount))")
                                .font(.caption)
                                .foregroundStyle(.green)
                        } else {
                            Text("記下各平台看到的價格，自動標出最低價")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    if let spread {
                        Text("價差 \(PriceCalculator.display(spread))")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.orange.opacity(0.15), in: Capsule())
                    }
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.up")
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 8) {
                    ForEach($prices) { $quote in
                        HStack(spacing: 8) {
                            Text(quote.platform.shortName)
                                .font(.subheadline.weight(.semibold))
                                .frame(width: 58, alignment: .leading)
                            TextField("價格", text: $quote.priceText)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 88)
                            TextField("備註", text: $quote.note)
                                .textFieldStyle(.roundedBorder)
                            if lowest?.platform == quote.platform {
                                Text("最低")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 3)
                                    .background(Color.green, in: Capsule())
                            }
                        }
                    }

                    Button("儲存這次比價", action: onSave)
                        .buttonStyle(.borderedProminent)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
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
