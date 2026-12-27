import PhotosUI
import SwiftUI
import UIKit

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @State private var pickerItem: PhotosPickerItem?
    @State private var recentRecords: [ComparisonRecord] = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: CyberTheme.spaceLG) {
                    header
                    heroCard
                    actionStack
                    recentHistory
                    platformRow
                }
                .padding(CyberTheme.spaceLG)
            }
            .background(CyberScreenBackground())
            .navigationTitle("比價快拍")
            .navigationBarTitleDisplayMode(.inline)
            .cyberScreenChrome()
        }
        .onAppear {
            recentRecords = Array(appState.historyStore.load().prefix(2))
        }
        .onChange(of: pickerItem) { _, newItem in
            Task { await importPickedItem(newItem) }
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            CyberCatAvatar(size: 42)
            VStack(alignment: .leading, spacing: 4) {
                Text("比價快拍")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(CyberTheme.textPrimary)
                CyberTelemetryLabel(text: "PRICE HUNTER  ·  ONLINE")
            }
            Spacer()
        }
    }

    private var heroCard: some View {
        ZStack(alignment: .bottomLeading) {
            Image("CyberCatHero")
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 248)
                .clipped()

            LinearGradient(
                colors: [
                    CyberTheme.obsidian.opacity(0.05),
                    CyberTheme.obsidian.opacity(0.35),
                    CyberTheme.obsidian.opacity(0.92),
                    CyberTheme.obsidian
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            ScanlineShimmer()
            HUDCornerBrackets()

            VStack(alignment: .leading, spacing: 6) {
                CyberTelemetryLabel(text: "雷達貓掃價系統 · ONLINE")
                Text("截一張圖，立刻比四個平台")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(CyberTheme.textPrimary)
                Text("適合小紅書關閉下載的筆記。裁切、辨識後直接打開淘寶、拼多多、京東、閒魚。")
                    .font(.subheadline)
                    .foregroundStyle(CyberTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
        }
        .frame(height: 248)
        .clipShape(RoundedRectangle(cornerRadius: CyberTheme.cardRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: CyberTheme.cardRadius, style: .continuous)
                .stroke(CyberTheme.neonBorder, lineWidth: 1)
        )
        .shadow(color: CyberTheme.cyan.opacity(0.18), radius: 16, y: 6)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("雷達貓掃價系統，目前在線")
    }

    private var actionStack: some View {
        VStack(spacing: CyberTheme.spaceSM) {
            Button {
                appState.openCrop(with: SampleScreenshotFactory.makeDemoScreenshot())
            } label: {
                Label("範例截圖體驗", systemImage: "sparkles.rectangle.stack")
            }
            .buttonStyle(CyberPrimaryButtonStyle())
            .accessibilityIdentifier("demoButton")

            PhotosPicker(selection: $pickerItem, matching: .images) {
                Label("匯入相簿截圖", systemImage: "photo.on.rectangle")
                    .font(.headline)
                    .foregroundStyle(CyberTheme.textPrimary)
                    .frame(maxWidth: .infinity, minHeight: CyberTheme.minTouch)
                    .background(CyberTheme.slateRaised, in: RoundedRectangle(cornerRadius: CyberTheme.controlRadius, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: CyberTheme.controlRadius, style: .continuous)
                            .stroke(CyberTheme.cyan.opacity(0.85), lineWidth: 1)
                    )
            }

            Button {
                appState.route = .shortcuts
            } label: {
                Label("背面輕點一鍵截圖教學", systemImage: "hand.tap.fill")
            }
            .buttonStyle(CyberOutlineButtonStyle(accent: CyberTheme.magenta))
        }
    }

    private var recentHistory: some View {
        VStack(alignment: .leading, spacing: CyberTheme.spaceSM) {
            HStack {
                Text("最近比價")
                    .font(.headline)
                    .foregroundStyle(CyberTheme.textPrimary)
                Spacer()
                Button("全部紀錄") { appState.route = .history }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(CyberTheme.cyan)
                    .frame(minHeight: CyberTheme.minTouch)
            }

            if recentRecords.isEmpty {
                HStack(spacing: 12) {
                    CyberCatAvatar(size: 40)
                    Text("還沒有紀錄。完成一次四平台比價後，最低價會出現在這裡。")
                        .font(.subheadline)
                        .foregroundStyle(CyberTheme.textSecondary)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .cyberCard()
            } else {
                ForEach(recentRecords) { record in
                    Button {
                        appState.reopen(record)
                    } label: {
                        HStack(spacing: 12) {
                            CyberCatAvatar(size: 34)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(record.keyword)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(CyberTheme.textPrimary)
                                    .lineLimit(1)
                                if let lowest = record.lowestQuote {
                                    Text("全網最低價 \(lowest.platform.shortName) \(PriceCalculator.display(lowest.amount))")
                                        .font(.caption.weight(.semibold).monospacedDigit())
                                        .foregroundStyle(CyberTheme.lime)
                                }
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(CyberTheme.textSecondary)
                        }
                        .padding(14)
                        .cyberCard(glow: CyberTheme.lime)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var platformRow: some View {
        VStack(alignment: .leading, spacing: CyberTheme.spaceSM) {
            Text("支援平台")
                .font(.headline)
                .foregroundStyle(CyberTheme.textPrimary)
            HStack(spacing: 10) {
                ForEach(ShoppingPlatform.allCases) { platform in
                    VStack(spacing: 8) {
                        Image(systemName: platform.symbolName)
                            .font(.title3)
                            .foregroundStyle(CyberTheme.cyan)
                        Text(platform.shortName)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(CyberTheme.textPrimary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 72)
                    .background(CyberTheme.slate, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(CyberTheme.hairline, lineWidth: 1)
                    )
                }
            }
        }
    }

    private func importPickedItem(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
            appState.openCrop(with: image)
        }
        pickerItem = nil
    }
}
