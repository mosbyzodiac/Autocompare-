import AppIntents
import UIKit

struct CompareScreenshotIntent: AppIntent {
    static var title: LocalizedStringResource = "傳給比價快拍"
    static var description = IntentDescription("接收螢幕截圖，開啟比價快拍並進入裁切比價流程。")
    static var openAppWhenRun = true
    static var isDiscoverable = true

    @Parameter(title: "截圖")
    var image: IntentFile

    static var parameterSummary: some ParameterSummary {
        Summary("把 \(\.$image) 傳給比價快拍")
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        let data = image.data
        if let uiImage = UIImage(data: data) {
            try SharedImportStore.savePendingImage(uiImage)
        } else {
            try SharedImportStore.savePendingImageData(data)
        }
        NotificationCenter.default.post(name: .autoCompareImportReady, object: nil)
        return .result()
    }
}

struct AutoCompareShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: CompareScreenshotIntent(),
            phrases: [
                "用\(.applicationName)比價",
                "把截圖傳給\(.applicationName)",
                "\(.applicationName)開始比價"
            ],
            shortTitle: "傳給比價快拍",
            systemImageName: "camera.viewfinder"
        )
    }
}

extension Notification.Name {
    static let autoCompareImportReady = Notification.Name("autoCompareImportReady")
}
