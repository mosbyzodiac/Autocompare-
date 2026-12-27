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
            .background(VercelTheme.canvas)
            .navigationTitle("四平台比價")
            .navigationBarTitleDisplayMode(.inline)
            .vercelScreenChrome()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("返回") { appState.route = .home }
                        .font(VercelTheme.body(.body, weight: .medium))
                        .foregroundStyle(VercelTheme.inkStrong)
                        .frame(minHeight: VercelTheme.minTouch)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("紀錄") { appState.route = .history }
                        .font(VercelTheme.body(.body, weight: .medium))
                        .foregroundStyle(VercelTheme.blue)
                        .frame(minHeight: VercelTheme.minTouch)
                }
            }
            .overlay(alignment: .top) {
                if let feedback {
                    Text(feedback)
                        .font(VercelTheme.body(.footnote, weight: .medium))
                        .foregroundStyle(VercelTheme.inkStrong)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(VercelTheme.canvas)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(VercelTheme.hairline, lineWidth: 1)
                        )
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
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(VercelTheme.secondary)
            TextField("商品關鍵字", text: $appState.searchQuery)
                .font(VercelTheme.body(.body))
                .foregroundStyle(VercelTheme.inkStrong)
                .textInputAutocapitalization(.never)
                .onSubmit { reloadAll() }
            Button("搜尋", action: reloadAll)
                .font(VercelTheme.body(.subheadline, weight: .semibold))
                .foregroundStyle(VercelTheme.blue)
                .frame(minWidth: VercelTheme.minTouch, minHeight: VercelTheme.minTouch)
        }
        .padding(.horizontal, 12)
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(VercelTheme.hairline, lineWidth: 1)
        )
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var platformTabs: some View {
        HStack(spacing: 0) {
            ForEach(ShoppingPlatform.allCases) { platform in
                Button {
                    selectedPlatform = platform
                } label: {
                    VStack(spacing: 8) {
                        Text(platform.tabTitle)
                            .font(VercelTheme.body(.subheadline, weight: selectedPlatform == platform ? .semibold : .regular))
                            .foregroundStyle(selectedPlatform == platform ? VercelTheme.ink : VercelTheme.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        Rectangle()
                            .fill(selectedPlatform == platform ? VercelTheme.ink : Color.clear)
                            .frame(height: 2)
                    }
                    .frame(maxWidth: .infinity, minHeight: VercelTheme.minTouch)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selectedPlatform == platform ? .isSelected : [])
            }
        }
        .padding(.horizontal, 8)
        .overlay(alignment: .bottom) {
            Rectangle().fill(VercelTheme.hairline).frame(height: 1)
        }
        .padding(.top, 4)
    }

    private var actionRow: some View {
        HStack(spacing: 8) {
            Button("複製圖片") {
                if let image = appState.croppedImage {
                    UIPasteboard.general.image = image
                }
                showFeedback("已複製商品圖")
            }
            .buttonStyle(VercelSecondaryButtonStyle())

            Button("開啟 App 搜圖") {
                copyImageAndOpenNativeApp()
            }
            .buttonStyle(VercelPrimaryButtonStyle())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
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
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(VercelTheme.hairline, lineWidth: 1)
        )
        .padding(.horizontal, 16)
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
    var tabTitle: String {
        switch self {
        case .taobao: return "淘寶 / 天貓"
        case .pinduoduo: return "拼多多"
        case .jd: return "京東"
        case .xianyu: return "閒魚"
        }
    }
}
