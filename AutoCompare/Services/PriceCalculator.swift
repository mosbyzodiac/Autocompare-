import Foundation

enum PriceCalculator {
    struct LowestQuote: Equatable {
        var platform: ShoppingPlatform
        var amount: Decimal
    }

    static func parsePrice(_ text: String) -> Decimal? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        var normalized = trimmed
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "，", with: "")
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "¥", with: "")
            .replacingOccurrences(of: "￥", with: "")
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: "NT", with: "")
            .replacingOccurrences(of: "元", with: "")
            .replacingOccurrences(of: "塊", with: "")
            .replacingOccurrences(of: "块", with: "")

        if normalized.hasPrefix("RMB") {
            normalized.removeFirst(3)
        }

        guard normalized.range(of: #"^\d+(\.\d+)?$"#, options: .regularExpression) != nil else {
            return nil
        }
        return Decimal(string: normalized)
    }

    static func lowestQuote(in quotes: [PlatformPrice]) -> LowestQuote? {
        let priced = quotes.compactMap { quote -> LowestQuote? in
            guard let amount = quote.amount else { return nil }
            return LowestQuote(platform: quote.platform, amount: amount)
        }
        return priced.min { lhs, rhs in
            if lhs.amount == rhs.amount {
                return platformOrder(lhs.platform) < platformOrder(rhs.platform)
            }
            return lhs.amount < rhs.amount
        }
    }

    static func priceSpread(in quotes: [PlatformPrice]) -> Decimal? {
        let amounts = quotes.compactMap(\.amount)
        guard amounts.count >= 2, let minValue = amounts.min(), let maxValue = amounts.max() else {
            return nil
        }
        return maxValue - minValue
    }

    static func savingsVersusHighest(in quotes: [PlatformPrice]) -> Decimal? {
        priceSpread(in: quotes)
    }

    private static func platformOrder(_ platform: ShoppingPlatform) -> Int {
        ShoppingPlatform.allCases.firstIndex(of: platform) ?? 0
    }
}
