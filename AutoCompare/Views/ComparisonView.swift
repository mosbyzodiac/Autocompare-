import SwiftUI
import UIKit

struct ComparisonView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selectedPlatform: ShoppingPlatform = .taobao
    @State private var showPriceSheet = false
    @State private var isEditingKeyword = false
    @State private var draftKeyword = ""
    @State private var feedback: String?

    private var lowest: PriceCalculator.LowestQuote? {
        PriceCalculator.lowestQuote(in: appState.prices)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                platformTabs
                webStack
                bottomBar
            }
            .background(VercelTheme.canvas)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .vercelScreenChrome()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        appState.route = .home
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(VercelTheme.inkStrong)
                            .frame(width: VercelTheme.minTouch, height: VercelTheme.minTouch)
                    }
                    .accessibilityLabel("返回")
                }
                ToolbarItem(placement: .principal) {
                    Button {
                        draftKeyword = appState.searchQuery
                        isEditingKeyword = true
                    } label: {
                        Text(appState.searchQuery)
                            .font(VercelTheme.body(.subheadline, weight: .semibold))
                            .foregroundStyle(VercelTheme.inkStrong)
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .frame(maxWidth: 168)
                    }
                    .accessibilityLabel("編輯關鍵字")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("以圖搜圖") {
                        copyImageAndOpenNativeApp()
                    }
                    .font(VercelTheme.body(.subheadline, weight: .medium))
                    .foregroundStyle(VercelTheme.inkStrong)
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
                                .stroke(VercelTheme.hairline, lineWidth: VercelTheme.hairlineWidth)
                        )
                        .padding(.top, 8)
                }
            }
            .sheet(isPresented: $showPriceSheet) {
                PriceSheet(
                    prices: $appState.prices,
                    onSave: {
                        appState.saveCurrentComparison()
                        showPriceSheet = false
                    }
                )
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
            }
            .alert("編輯關鍵字", isPresented: $isEditingKeyword) {
                TextField("商品關鍵字", text: $draftKeyword)
                Button("取消", role: .cancel) {}
                Button("搜尋") {
                    let query = draftKeyword.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !query.isEmpty else { return }
                    appState.searchQuery = query
                    appState.webTabs.loadAll(query: query)
                }
            }
            .onAppear {
                if appState.expandPriceBarOnLaunch {
                    showPriceSheet = true
                }
            }
        }
    }

    private var platformTabs: some View {
        HStack(spacing: 0) {
            ForEach(ShoppingPlatform.allCases) { platform in
                Button {
                    selectedPlatform = platform
                } label: {
                    VStack(spacing: 8) {
                        Text(platform.shortName)
                            .font(VercelTheme.body(.subheadline, weight: selectedPlatform == platform ? .semibold : .regular))
                            .foregroundStyle(selectedPlatform == platform ? VercelTheme.ink : VercelTheme.secondary)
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
        .overlay(alignment: .bottom) { Hairline() }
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
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var bottomBar: some View {
        HStack {
            if let lowest {
                Text("最低 \(PriceCalculator.display(lowest.amount))")
                    .font(VercelTheme.mono(.body, weight: .semibold))
                    .foregroundStyle(VercelTheme.ink)
            } else {
                Text("尚無記價")
                    .font(VercelTheme.body(.body))
                    .foregroundStyle(VercelTheme.secondary)
            }
            Spacer()
            Button("記價 / 看總表") {
                showPriceSheet = true
            }
            .font(VercelTheme.body(.subheadline, weight: .semibold))
            .foregroundStyle(VercelTheme.inkStrong)
            .frame(minHeight: VercelTheme.minTouch)
            .accessibilityIdentifier("priceBarToggle")
        }
        .padding(.horizontal, 20)
        .frame(height: 48)
        .background(VercelTheme.canvas)
        .overlay(alignment: .top) { Hairline() }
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
