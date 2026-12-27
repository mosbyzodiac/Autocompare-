import XCTest
@testable import AutoCompare

final class PriceCalculatorTests: XCTestCase {
    func testParsesYuanPricesWithSymbolsAndCommas() {
        XCTAssertEqual(PriceCalculator.parsePrice("¥1,299"), Decimal(string: "1299"))
        XCTAssertEqual(PriceCalculator.parsePrice("1299元"), Decimal(string: "1299"))
        XCTAssertEqual(PriceCalculator.parsePrice("  88.5 "), Decimal(string: "88.5"))
        XCTAssertEqual(PriceCalculator.parsePrice("NT$2,480"), Decimal(string: "2480"))
        XCTAssertNil(PriceCalculator.parsePrice(""))
        XCTAssertNil(PriceCalculator.parsePrice("暫無報價"))
    }

    func testHighlightsLowestPriceAcrossFourPlatforms() {
        let quotes = [
            PlatformPrice(platform: .taobao, priceText: "1299", note: ""),
            PlatformPrice(platform: .pinduoduo, priceText: "999", note: "百億補貼"),
            PlatformPrice(platform: .jd, priceText: "1199", note: ""),
            PlatformPrice(platform: .xianyu, priceText: "860", note: "九成新")
        ]

        let lowest = PriceCalculator.lowestQuote(in: quotes)
        XCTAssertEqual(lowest?.platform, .xianyu)
        XCTAssertEqual(lowest?.amount, Decimal(string: "860"))
    }

    func testPriceSpreadIsDifferenceBetweenHighestAndLowest() {
        let quotes = [
            PlatformPrice(platform: .taobao, priceText: "1299", note: ""),
            PlatformPrice(platform: .pinduoduo, priceText: "999", note: ""),
            PlatformPrice(platform: .jd, priceText: "", note: ""),
            PlatformPrice(platform: .xianyu, priceText: "860", note: "")
        ]

        XCTAssertEqual(PriceCalculator.priceSpread(in: quotes), Decimal(string: "439"))
        XCTAssertEqual(PriceCalculator.savingsVersusHighest(in: quotes), Decimal(string: "439"))
    }

    func testIgnoresMissingPricesWhenOnlyOneQuoteExists() {
        let quotes = [
            PlatformPrice(platform: .taobao, priceText: "500", note: ""),
            PlatformPrice(platform: .pinduoduo, priceText: "", note: ""),
            PlatformPrice(platform: .jd, priceText: "abc", note: ""),
            PlatformPrice(platform: .xianyu, priceText: "", note: "")
        ]

        XCTAssertEqual(PriceCalculator.lowestQuote(in: quotes)?.platform, .taobao)
        XCTAssertNil(PriceCalculator.priceSpread(in: quotes))
    }

    func testTieKeepsFirstLowestPlatformInTabOrder() {
        let quotes = [
            PlatformPrice(platform: .taobao, priceText: "100", note: ""),
            PlatformPrice(platform: .pinduoduo, priceText: "100", note: ""),
            PlatformPrice(platform: .jd, priceText: "120", note: ""),
            PlatformPrice(platform: .xianyu, priceText: "130", note: "")
        ]

        XCTAssertEqual(PriceCalculator.lowestQuote(in: quotes)?.platform, .taobao)
    }
}
