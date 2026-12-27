import Foundation

struct PlatformPrice: Codable, Equatable, Identifiable, Hashable {
    var platform: ShoppingPlatform
    var priceText: String
    var note: String

    var id: String { platform.rawValue }

    var amount: Decimal? {
        PriceCalculator.parsePrice(priceText)
    }

    static func emptyQuotes() -> [PlatformPrice] {
        ShoppingPlatform.allCases.map { PlatformPrice(platform: $0, priceText: "", note: "") }
    }
}

struct ComparisonRecord: Codable, Equatable, Identifiable, Hashable {
    var id: UUID
    var keyword: String
    var createdAt: Date
    var thumbnailJPEG: Data?
    var prices: [PlatformPrice]

    var lowestQuote: PriceCalculator.LowestQuote? {
        PriceCalculator.lowestQuote(in: prices)
    }
}
