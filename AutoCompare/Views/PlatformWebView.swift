import SwiftUI
import WebKit

struct PlatformWebView: UIViewRepresentable {
    let webView: WKWebView
    var isActive: Bool = true

    func makeUIView(context: Context) -> WKWebView {
        applyActiveState(to: webView)
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        applyActiveState(to: uiView)
    }

    private func applyActiveState(to uiView: WKWebView) {
        // WKWebView ignores SwiftUI opacity, so hide inactive tabs in UIKit.
        uiView.isHidden = !isActive
        uiView.alpha = isActive ? 1 : 0
        uiView.isUserInteractionEnabled = isActive
        uiView.accessibilityElementsHidden = !isActive
    }
}
