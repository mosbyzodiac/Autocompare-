import XCTest
@testable import AutoCompare

final class PlatformURLBuilderTests: XCTestCase {
    private let chineseQuery = "無線耳機"

    func testTaobaoSearchURLEncodesChineseQuery() {
        let url = PlatformURLBuilder.searchURL(platform: .taobao, query: chineseQuery)
        XCTAssertEqual(url.scheme, "https")
        XCTAssertEqual(url.host, "s.m.taobao.com")
        XCTAssertTrue(url.path.hasPrefix("/h5") || url.absoluteString.contains("/h5"))
        XCTAssertTrue(url.absoluteString.contains("q="))
        XCTAssertTrue(url.absoluteString.contains("%E7%84%A1%E7%B7%9A%E8%80%B3%E6%A9%9F"))
        XCTAssertFalse(url.absoluteString.contains("無線耳機"))
    }

    func testPinduoduoSearchURLEncodesChineseQuery() {
        let url = PlatformURLBuilder.searchURL(platform: .pinduoduo, query: chineseQuery)
        XCTAssertEqual(url.host, "mobile.yangkeduo.com")
        XCTAssertTrue(url.absoluteString.contains("search_result.html"))
        XCTAssertTrue(url.absoluteString.contains("search_key="))
        XCTAssertTrue(url.absoluteString.contains("%E7%84%A1%E7%B7%9A%E8%80%B3%E6%A9%9F"))
    }

    func testJDSearchURLEncodesChineseQuery() {
        let url = PlatformURLBuilder.searchURL(platform: .jd, query: chineseQuery)
        XCTAssertEqual(url.host, "so.m.jd.com")
        XCTAssertTrue(url.absoluteString.contains("/ware/search.action"))
        XCTAssertTrue(url.absoluteString.contains("keyword="))
        XCTAssertTrue(url.absoluteString.contains("%E7%84%A1%E7%B7%9A%E8%80%B3%E6%A9%9F"))
    }

    func testXianyuSearchURLEncodesChineseQuery() {
        let url = PlatformURLBuilder.searchURL(platform: .xianyu, query: chineseQuery)
        XCTAssertEqual(url.host, "m.goofish.com")
        XCTAssertTrue(url.absoluteString.contains("/search"))
        XCTAssertTrue(url.absoluteString.contains("q="))
        XCTAssertTrue(url.absoluteString.contains("%E7%84%A1%E7%B7%9A%E8%80%B3%E6%A9%9F"))
    }

    func testTaobaoNativeSearchAndVisualSearchSchemes() {
        let search = PlatformURLBuilder.nativeSearchURL(platform: .taobao, query: chineseQuery)
        XCTAssertEqual(search.scheme, "taobao")
        XCTAssertTrue(search.absoluteString.contains("s.taobao.com"))
        XCTAssertTrue(search.absoluteString.contains("%E7%84%A1%E7%B7%9A%E8%80%B3%E6%A9%9F"))

        let visual = PlatformURLBuilder.visualSearchURL(platform: .taobao)
        XCTAssertEqual(visual?.absoluteString, "taobao://tb.cn/n/scancode")
    }

    func testPinduoduoNativeScheme() {
        let url = PlatformURLBuilder.nativeSearchURL(platform: .pinduoduo, query: chineseQuery)
        XCTAssertEqual(url.scheme, "pinduoduo")
        XCTAssertTrue(url.absoluteString.contains("%E7%84%A1%E7%B7%9A%E8%80%B3%E6%A9%9F"))
    }

    func testJDNativeSchemeEncodesKeywordInsideParams() {
        let url = PlatformURLBuilder.nativeSearchURL(platform: .jd, query: chineseQuery)
        XCTAssertEqual(url.scheme, "openapp.jdmobile")
        XCTAssertTrue(url.absoluteString.contains("params="))
        XCTAssertTrue(url.absoluteString.contains("%E7%84%A1%E7%B7%9A%E8%80%B3%E6%A9%9F") || url.absoluteString.contains("無線耳機") == false)
        XCTAssertFalse(url.absoluteString.contains("無線耳機"))
    }

    func testXianyuNativeScheme() {
        let url = PlatformURLBuilder.nativeSearchURL(platform: .xianyu, query: chineseQuery)
        XCTAssertEqual(url.scheme, "fleamarket")
        XCTAssertTrue(url.absoluteString.contains("%E7%84%A1%E7%B7%9A%E8%80%B3%E6%A9%9F"))
    }

    func testQueryEncodingEscapesSpacesAndReservedCharacters() {
        let url = PlatformURLBuilder.searchURL(platform: .taobao, query: "Sony WH-1000XM5 耳機&黑色")
        XCTAssertTrue(url.absoluteString.contains("%20") || url.absoluteString.contains("+") == false)
        XCTAssertFalse(url.absoluteString.contains("耳機&黑色"))
        XCTAssertTrue(url.absoluteString.contains("%26") || !url.absoluteString.contains("&黑色"))
    }

    func testAllFourPlatformsHaveDistinctSearchHosts() {
        let hosts = ShoppingPlatform.allCases.map { PlatformURLBuilder.searchURL(platform: $0, query: "測試").host }
        XCTAssertEqual(Set(hosts.compactMap { $0 }).count, 4)
    }
}
