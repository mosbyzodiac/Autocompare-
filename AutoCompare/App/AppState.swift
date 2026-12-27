import SwiftUI
import UIKit

@MainActor
final class AppState: ObservableObject {
    enum Route: Equatable {
        case home
        case crop
        case compare
        case history
        case shortcuts
    }

    @Published var route: Route = .home
    @Published var sourceImage: UIImage?
    @Published var croppedImage: UIImage?
    @Published var searchQuery: String = ""
    @Published var prices: [PlatformPrice] = PlatformPrice.emptyQuotes()
    @Published var activeRecordID: UUID?
    @Published var bannerMessage: String?
    @Published var expandPriceBarOnLaunch = false

    let historyStore: HistoryStore
    let webTabs = WebTabStore()

    init(historyStore: HistoryStore = .shared) {
        self.historyStore = historyStore
        applyLaunchArguments()
    }

    func openCrop(with image: UIImage) {
        sourceImage = image
        croppedImage = image
        searchQuery = ""
        prices = PlatformPrice.emptyQuotes()
        activeRecordID = nil
        route = .crop
    }

    func startCompare(cropped: UIImage, query: String) {
        croppedImage = cropped
        searchQuery = query
        webTabs.loadAll(query: query)
        route = .compare
    }

    func reopen(_ record: ComparisonRecord) {
        activeRecordID = record.id
        searchQuery = record.keyword
        prices = record.prices.isEmpty ? PlatformPrice.emptyQuotes() : record.prices
        if let data = record.thumbnailJPEG {
            croppedImage = UIImage(data: data)
            sourceImage = croppedImage
        }
        webTabs.loadAll(query: record.keyword)
        route = .compare
    }

    func consumePendingImportIfNeeded() {
        guard SharedImportStore.hasPendingImport(), let image = SharedImportStore.loadPendingImage() else {
            return
        }
        SharedImportStore.clearPendingImage()
        openCrop(with: image)
    }

    func saveCurrentComparison() {
        let thumbnail = croppedImage?.jpegData(compressionQuality: 0.6)
        let record = ComparisonRecord(
            id: activeRecordID ?? UUID(),
            keyword: searchQuery,
            createdAt: Date(),
            thumbnailJPEG: thumbnail,
            prices: prices
        )
        activeRecordID = record.id
        try? historyStore.upsert(record)
        bannerMessage = "已儲存到比價紀錄"
    }

    private func applyLaunchArguments() {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-AutoCompareDemo") {
            openCrop(with: SampleScreenshotFactory.makeDemoScreenshot())
        } else if arguments.contains("-AutoCompareCompare") {
            let image = SampleScreenshotFactory.makeDemoScreenshot()
            sourceImage = image
            croppedImage = image
            searchQuery = SampleScreenshotFactory.demoQuery
            prices = [
                PlatformPrice(platform: .taobao, priceText: "1299", note: "官方旗艦"),
                PlatformPrice(platform: .pinduoduo, priceText: "999", note: "百億補貼"),
                PlatformPrice(platform: .jd, priceText: "1199", note: "自營"),
                PlatformPrice(platform: .xianyu, priceText: "860", note: "九成新")
            ]
            webTabs.loadAll(query: searchQuery)
            route = .compare
            saveCurrentComparison()
            expandPriceBarOnLaunch = arguments.contains("-AutoCompareExpandPriceBar")
        }
    }
}
