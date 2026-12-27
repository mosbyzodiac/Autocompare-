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
            .background(Color(.systemGroupedBackground))
            .navigationTitle("四平台比價")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("返回") { appState.route = .home }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("紀錄") { appState.route = .history }
                }
            }
            .overlay(alignment: .top) {
                if let feedback {
                    Text(feedback)
                        .font(.footnote.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.top, 8)
                }
            }
        }
    }

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("商品關鍵字", text: $appState.searchQuery)
                .textInputAutocapitalization(.never)
                .onSubmit { reloadAll() }
            Button("搜尋", action: reloadAll)
                .font(.subheadline.weight(.semibold))
        }
        .padding(10)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.horizontal, 12)
        .padding(.top, 8)
    }

    private var platformTabs: some View {
        HStack(spacing: 8) {
            ForEach(ShoppingPlatform.allCases) { platform in
                Button {
                    selectedPlatform = platform
                } label: {
                    Text(platform.shortName)
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            selectedPlatform == platform ? Color.accentColor : Color(.secondarySystemGroupedBackground),
                            in: Capsule()
                        )
                        .foregroundStyle(selectedPlatform == platform ? Color.white : Color.primary)
                }
                .buttonStyle(.plain)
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
                Label("複製商品圖並跳原生 App 搜圖", systemImage: "camera.viewfinder")
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .buttonStyle(.borderedProminent)

            Button {
                appState.webTabs.reload(selectedPlatform)
            } label: {
                Image(systemName: "arrow.clockwise")
            }
            .buttonStyle(.bordered)

            Button {
                let url = PlatformURLBuilder.searchURL(platform: selectedPlatform, query: appState.searchQuery)
                UIApplication.shared.open(url)
            } label: {
                Image(systemName: "safari")
            }
            .buttonStyle(.bordered)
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
