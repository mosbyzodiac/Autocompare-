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
            .background(SweetCanvasBackground())
            .navigationTitle("四平台比價")
            .navigationBarTitleDisplayMode(.inline)
            .sweetScreenChrome()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("返回") { appState.route = .home }
                        .font(SweetTheme.rounded(.body, weight: .semibold))
                        .frame(minHeight: SweetTheme.minTouch)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("紀錄") { appState.route = .history }
                        .font(SweetTheme.rounded(.body, weight: .semibold))
                        .frame(minHeight: SweetTheme.minTouch)
                }
            }
            .overlay(alignment: .top) {
                if let feedback {
                    Text(feedback)
                        .font(SweetTheme.rounded(.footnote, weight: .bold))
                        .foregroundStyle(SweetTheme.cocoa)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(SweetTheme.butterSoft, in: Capsule())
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
                .foregroundStyle(SweetTheme.strawberryDeep)
            TextField("商品關鍵字", text: $appState.searchQuery)
                .font(SweetTheme.rounded(.body, weight: .medium))
                .foregroundStyle(SweetTheme.cocoa)
                .textInputAutocapitalization(.never)
                .onSubmit { reloadAll() }
            Button("搜尋", action: reloadAll)
                .font(SweetTheme.rounded(.subheadline, weight: .bold))
                .foregroundStyle(SweetTheme.strawberryDeep)
                .frame(minWidth: SweetTheme.minTouch, minHeight: SweetTheme.minTouch)
        }
        .padding(.horizontal, 12)
        .background(SweetTheme.marshmallow, in: Capsule())
        .overlay(Capsule().stroke(SweetTheme.hairline, lineWidth: 1))
        .padding(.horizontal, 12)
        .padding(.top, 8)
    }

    private var platformTabs: some View {
        HStack(spacing: 8) {
            ForEach(ShoppingPlatform.allCases) { platform in
                Button {
                    selectedPlatform = platform
                } label: {
                    Text(platform.tabTitle)
                        .font(SweetTheme.rounded(.caption, weight: .bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(selectedPlatform == platform ? .white : SweetTheme.cocoa)
                        .frame(maxWidth: .infinity, minHeight: SweetTheme.pillHeight)
                        .background(
                            selectedPlatform == platform ? AnyShapeStyle(SweetTheme.strawberryGradient) : AnyShapeStyle(SweetTheme.marshmallow),
                            in: Capsule()
                        )
                        .overlay(
                            Capsule().stroke(selectedPlatform == platform ? Color.clear : SweetTheme.hairline, lineWidth: 1)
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
                Label("複製商品圖跳拍立淘", systemImage: "tag.fill")
                    .font(SweetTheme.rounded(.caption, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: SweetTheme.pillHeight)
                    .padding(.horizontal, 10)
                    .background(SweetTheme.strawberryGradient, in: Capsule())
            }
            .buttonStyle(.plain)

            Button {
                appState.webTabs.reload(selectedPlatform)
            } label: {
                Image(systemName: "arrow.clockwise")
                    .foregroundStyle(SweetTheme.strawberryDeep)
                    .frame(width: SweetTheme.pillHeight, height: SweetTheme.pillHeight)
                    .background(SweetTheme.marshmallow, in: Circle())
                    .overlay(Circle().stroke(SweetTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("重新載入")

            Button {
                let url = PlatformURLBuilder.searchURL(platform: selectedPlatform, query: appState.searchQuery)
                UIApplication.shared.open(url)
            } label: {
                Image(systemName: "safari")
                    .foregroundStyle(SweetTheme.cocoa)
                    .frame(width: SweetTheme.pillHeight, height: SweetTheme.pillHeight)
                    .background(SweetTheme.lilacSoft, in: Circle())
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
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(SweetTheme.hairline, lineWidth: 1)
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
    var tabTitle: String {
        switch self {
        case .taobao: return "淘寶／天貓"
        case .pinduoduo: return "拼多多"
        case .jd: return "京東"
        case .xianyu: return "閒魚"
        }
    }
}
