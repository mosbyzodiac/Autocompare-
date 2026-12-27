import Foundation
import WebKit

@MainActor
final class WebTabStore: ObservableObject {
    private(set) var webViews: [ShoppingPlatform: WKWebView] = [:]
    @Published var isLoading: [ShoppingPlatform: Bool] = [:]

    init() {
        for platform in ShoppingPlatform.allCases {
            webViews[platform] = Self.makeWebView()
            isLoading[platform] = false
        }
    }

    func webView(for platform: ShoppingPlatform) -> WKWebView {
        if let existing = webViews[platform] {
            return existing
        }
        let created = Self.makeWebView()
        webViews[platform] = created
        return created
    }

    func loadAll(query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        for platform in ShoppingPlatform.allCases {
            load(platform: platform, query: trimmed)
        }
    }

    func load(platform: ShoppingPlatform, query: String) {
        let url = PlatformURLBuilder.searchURL(platform: platform, query: query)
        webView(for: platform).load(URLRequest(url: url))
    }

    func reload(_ platform: ShoppingPlatform) {
        webView(for: platform).reload()
    }

    private static func makeWebView() -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        let webView = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 640), configuration: configuration)
        webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        return webView
    }
}
