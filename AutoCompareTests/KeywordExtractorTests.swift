import XCTest
@testable import AutoCompare

final class KeywordExtractorTests: XCTestCase {
    func testDropsXiaohongshuChromeAndKeepsProductTitle() {
        let ocr = """
        小紅書
        關注
        索尼 WH-1000XM5 無線降噪耳機 黑色
        1.2萬
        說點什麼...
        點讚
        收藏
        評論
        """

        let keywords = KeywordExtractor.extract(from: ocr)
        XCTAssertFalse(keywords.isEmpty)
        XCTAssertTrue(keywords.contains(where: { $0.contains("WH-1000XM5") || $0.contains("索尼") }))
        XCTAssertFalse(keywords.contains("關注"))
        XCTAssertFalse(keywords.contains("小紅書"))
        XCTAssertFalse(keywords.contains("點讚"))
        XCTAssertFalse(keywords.contains("說點什麼..."))
    }

    func testPrimaryQueryPrefersProductLineOverNoise() {
        let ocr = """
        筆記
        已關注
        Apple AirPods Pro 2 USB-C
        分享
        128
        """
        let query = KeywordExtractor.primaryQuery(from: ocr)
        XCTAssertTrue(query.contains("AirPods") || query.contains("Apple"))
        XCTAssertFalse(query.contains("已關注"))
        XCTAssertFalse(query.contains("分享"))
    }

    func testCleansWhitespaceAndDuplicateLines() {
        let ocr = """
          戴森吹風機 HD15  

        戴森吹風機 HD15
        戴森
        """
        let keywords = KeywordExtractor.extract(from: ocr)
        XCTAssertEqual(keywords.filter { $0 == "戴森吹風機 HD15" }.count, 1)
        XCTAssertTrue(keywords.contains("戴森吹風機 HD15"))
    }

    func testRejectsPureEngagementCountsAndEmptyInput() {
        XCTAssertTrue(KeywordExtractor.extract(from: "").isEmpty)
        XCTAssertTrue(KeywordExtractor.extract(from: "   \n  ").isEmpty)

        let keywords = KeywordExtractor.extract(from: "3.4萬\n128\n2024-01-02\n讚")
        XCTAssertTrue(keywords.isEmpty)
    }

    func testKeepsEnglishModelNumbersMixedWithChinese() {
        let keywords = KeywordExtractor.extract(from: "任天堂 Switch OLED 白色主機\n首頁\n購物")
        XCTAssertTrue(keywords.contains(where: { $0.contains("Switch") && $0.contains("OLED") }))
        XCTAssertFalse(keywords.contains("首頁"))
        XCTAssertFalse(keywords.contains("購物"))
    }
}
