import XCTest
@testable import AutoCompare

final class HistoryStoreTests: XCTestCase {
    private var fileURL: URL!
    private var store: HistoryStore!

    override func setUpWithError() throws {
        fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("autocompare-history-\(UUID().uuidString).json")
        store = HistoryStore(fileURL: fileURL)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: fileURL)
        store = nil
        fileURL = nil
    }

    func testStartsEmptyWhenFileDoesNotExist() {
        XCTAssertTrue(store.load().isEmpty)
    }

    func testPersistsAndReloadsComparisonRecords() throws {
        let record = ComparisonRecord(
            id: UUID(),
            keyword: "索尼 WH-1000XM5",
            createdAt: Date(timeIntervalSince1970: 1_700_000_000),
            thumbnailJPEG: Data([0xFF, 0xD8, 0xFF]),
            prices: [
                PlatformPrice(platform: .taobao, priceText: "1299", note: ""),
                PlatformPrice(platform: .pinduoduo, priceText: "999", note: "補貼"),
                PlatformPrice(platform: .jd, priceText: "1199", note: ""),
                PlatformPrice(platform: .xianyu, priceText: "860", note: "二手")
            ]
        )

        try store.upsert(record)

        let reloaded = HistoryStore(fileURL: fileURL).load()
        XCTAssertEqual(reloaded.count, 1)
        XCTAssertEqual(reloaded[0].id, record.id)
        XCTAssertEqual(reloaded[0].keyword, "索尼 WH-1000XM5")
        XCTAssertEqual(reloaded[0].prices.count, 4)
        XCTAssertEqual(reloaded[0].thumbnailJPEG, Data([0xFF, 0xD8, 0xFF]))
        XCTAssertEqual(PriceCalculator.lowestQuote(in: reloaded[0].prices)?.platform, .xianyu)
    }

    func testUpsertReplacesExistingRecordAndKeepsNewestFirst() throws {
        let firstID = UUID()
        let secondID = UUID()
        try store.upsert(
            ComparisonRecord(
                id: firstID,
                keyword: "舊關鍵字",
                createdAt: Date(timeIntervalSince1970: 100),
                thumbnailJPEG: nil,
                prices: PlatformPrice.emptyQuotes()
            )
        )
        try store.upsert(
            ComparisonRecord(
                id: secondID,
                keyword: "新關鍵字",
                createdAt: Date(timeIntervalSince1970: 200),
                thumbnailJPEG: nil,
                prices: PlatformPrice.emptyQuotes()
            )
        )
        try store.upsert(
            ComparisonRecord(
                id: firstID,
                keyword: "更新後的關鍵字",
                createdAt: Date(timeIntervalSince1970: 300),
                thumbnailJPEG: nil,
                prices: PlatformPrice.emptyQuotes()
            )
        )

        let records = store.load()
        XCTAssertEqual(records.map(\.id), [firstID, secondID])
        XCTAssertEqual(records.first?.keyword, "更新後的關鍵字")
    }

    func testDeleteRemovesRecordFromDisk() throws {
        let keep = ComparisonRecord(
            id: UUID(),
            keyword: "保留",
            createdAt: Date(),
            thumbnailJPEG: nil,
            prices: PlatformPrice.emptyQuotes()
        )
        let remove = ComparisonRecord(
            id: UUID(),
            keyword: "刪除",
            createdAt: Date(),
            thumbnailJPEG: nil,
            prices: PlatformPrice.emptyQuotes()
        )
        try store.upsert(keep)
        try store.upsert(remove)
        try store.delete(id: remove.id)

        let records = HistoryStore(fileURL: fileURL).load()
        XCTAssertEqual(records.map(\.keyword), ["保留"])
    }
}
