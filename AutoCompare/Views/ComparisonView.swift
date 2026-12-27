import SwiftUI
import UIKit

struct ComparisonView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selectedPlatform: ShoppingPlatform = .taobao
    @State private var isPriceBarExpanded = false
    @State private var feedback: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchBar
                platformTabs
                actionRow
                webStack
                PriceComparisonBar(
                    prices: $appState.prices,
                    isExpanded: $isPriceBarExpanded,
                    onSave: { appState.saveCurrentComparison() }
                )
            }
            .background(CyberTheme.obsidian)
            .navigationTitle("四平台比價")
            .navigationBarTitleDisplayMode(.inline)
            .cyberScreenChrome()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("返回") { appState.route = .home }
                        .frame(minHeight: CyberTheme.minTouch)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("紀錄") { appState.route = .history }
                        .frame(minHeight: CyberTheme.minTouch)
                }
            }
            .overlay(alignment: .top) {
                if let feedback {
                    Text(feedback)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(CyberTheme.textPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(CyberTheme.slateRaised, in: Capsule())
                        .overlay(Capsule().stroke(CyberTheme.cyan.opacity(0.5), lineWidth: 1))
                        .padding(.top, 8)
                }
            }
            .onAppear {
                if appState.expandPriceBarOnLaunch {
                    isPriceBarExpanded = true
                }
            }
        }
    }

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(CyberTheme.cyan)
            TextField("商品關鍵字", text: $appState.searchQuery)
                .textInputAutocapitalization(.never)
                .foregroundStyle(CyberTheme.textPrimary)
                .onSubmit { reloadAll() }
            Button("搜尋", action: reloadAll)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(CyberTheme.cyan)
                .frame(minWidth: CyberTheme.minTouch, minHeight: CyberTheme.minTouch)
        }
        .padding(.horizontal, 10)
        .background(CyberTheme.slate, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(CyberTheme.cyan.opacity(0.4), lineWidth: 1)
        )
        .padding(.horizontal, 12)
        .padding(.top, 8)
    }

    private var platformTabs: some View {
        HStack(spacing: 8) {
            ForEach(ShoppingPlatform.allCases) { platform in
                Button {
                    selectedPlatform = platform
                } label: {
                    VStack(spacing: 4) {
                        Text(platform.shortName)
                            .font(.subheadline.weight(.semibold))
                        Capsule()
                            .fill(selectedPlatform == platform ? platform.neonAccent : Color.clear)
                            .frame(height: 3)
                    }
                    .foregroundStyle(selectedPlatform == platform ? CyberTheme.textPrimary : CyberTheme.textSecondary)
                    .frame(maxWidth: .infinity, minHeight: CyberTheme.minTouch)
                    .background(
                        selectedPlatform == platform ? CyberTheme.slateRaised : CyberTheme.slate,
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(selectedPlatform == platform ? platform.neonAccent.opacity(0.9) : CyberTheme.hairline, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selectedPlatform == platform ? .isSelected : [])
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private var actionRow: some View {
        HStack(spacing: 8) {
            Button {
                copyImageAndOpenNativeApp()
            } label: {
                Label("複製商品圖跳拍立淘", systemImage: "camera.viewfinder")
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(CyberTheme.obsidian)
                    .frame(maxWidth: .infinity, minHeight: CyberTheme.minTouch)
                    .padding(.horizontal, 10)
                    .background(CyberTheme.cyan, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)

            Button {
                appState.webTabs.reload(selectedPlatform)
            } label: {
                Image(systemName: "arrow.clockwise")
                    .foregroundStyle(CyberTheme.cyan)
                    .frame(width: CyberTheme.minTouch, height: CyberTheme.minTouch)
                    .background(CyberTheme.slate, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(CyberTheme.cyan.opacity(0.45), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("重新載入")

            Button {
                let url = PlatformURLBuilder.searchURL(platform: selectedPlatform, query: appState.searchQuery)
                UIApplication.shared.open(url)
            } label: {
                Image(systemName: "safari")
                    .foregroundStyle(CyberTheme.magenta)
                    .frame(width: CyberTheme.minTouch, height: CyberTheme.minTouch)
                    .background(CyberTheme.slate, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(CyberTheme.magenta.opacity(0.45), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("在 Safari 開啟")
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
    }

    private var webStack: some View {
        ZStack {
            ForEach(ShoppingPlatform.allCases) { platform in
                PlatformWebView(
                    webView: appState.webTabs.webView(for: platform),
                    isActive: selectedPlatform == platform
                )
                .opacity(selectedPlatform == platform ? 1 : 0)
                .zIndex(selectedPlatform == platform ? 1 : 0)
                .allowsHitTesting(selectedPlatform == platform)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(CyberTheme.cyan.opacity(0.28), lineWidth: 1)
        )
        .padding(.horizontal, 8)
    }

    private func reloadAll() {
        appState.webTabs.loadAll(query: appState.searchQuery)
    }

    private func copyImageAndOpenNativeApp() {
        if let image = appState.croppedImage {
            UIPasteboard.general.image = image
        }

        let visual = PlatformURLBuilder.visualSearchURL(platform: selectedPlatform)
        let native = PlatformURLBuilder.nativeSearchURL(platform: selectedPlatform, query: appState.searchQuery)
        let target = visual ?? native

        if UIApplication.shared.canOpenURL(target) {
            UIApplication.shared.open(target)
            showFeedback("已複製商品圖，正在打開\(selectedPlatform.shortName)")
        } else if UIApplication.shared.canOpenURL(native) {
            UIApplication.shared.open(native)
            showFeedback("已複製商品圖，正在打開\(selectedPlatform.shortName)搜尋")
        } else {
            showFeedback("已複製商品圖。模擬器未安裝\(selectedPlatform.shortName)，可貼上後用 App 搜圖。")
        }
    }

    private func showFeedback(_ message: String) {
        feedback = message
        Task {
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            if feedback == message {
                feedback = nil
            }
        }
    }
}

extension ShoppingPlatform {
    var neonAccent: Color {
        switch self {
        case .taobao: return CyberTheme.magenta
        case .pinduoduo: return CyberTheme.amber
        case .jd: return CyberTheme.cyan
        case .xianyu: return CyberTheme.lime
        }
    }
}
