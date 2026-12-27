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
                VStack(alignment: .leading, spacing: 28) {
                    header
                    actionStack
                    recentHistory
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 32)
            }
            .background(VercelTheme.canvas)
            .navigationBarTitleDisplayMode(.inline)
            .vercelScreenChrome()
        }
        .onAppear {
            recentRecords = Array(appState.historyStore.load().prefix(4))
        }
        .onChange(of: pickerItem) { _, newItem in
            Task { await importPickedItem(newItem) }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(VercelTheme.ink)
                    .frame(width: 28, height: 28)
                    .overlay(
                        Image(systemName: "rectangle.split.2x1")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                    )
                    .accessibilityHidden(true)
                Text("比價快拍")
                    .font(VercelTheme.title(.largeTitle))
                    .tracking(-0.6)
                    .foregroundStyle(VercelTheme.ink)
            }
            Text("截圖小紅書商品，四平台快速比價")
                .font(VercelTheme.body(.body))
                .foregroundStyle(VercelTheme.secondary)
        }
        .padding(.top, 8)
    }

    private var actionStack: some View {
        VStack(spacing: 10) {
            PhotosPicker(selection: $pickerItem, matching: .images) {
                Text("從相簿選圖比價")
                    .font(VercelTheme.body(.headline, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: VercelTheme.controlHeight)
                    .background(VercelTheme.ink, in: RoundedRectangle(cornerRadius: VercelTheme.radius, style: .continuous))
            }

            Button("體驗範例商品") {
                appState.openCrop(with: SampleScreenshotFactory.makeDemoScreenshot())
            }
            .buttonStyle(VercelSecondaryButtonStyle())
            .accessibilityIdentifier("demoButton")

            Button("設定捷徑") {
                appState.route = .shortcuts
            }
            .buttonStyle(VercelSecondaryButtonStyle())
        }
    }

    private var recentHistory: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("最近比價")
                    .font(VercelTheme.body(.headline, weight: .semibold))
                    .foregroundStyle(VercelTheme.inkStrong)
                Spacer()
                Button("全部") { appState.route = .history }
                    .font(VercelTheme.body(.subheadline, weight: .medium))
                    .foregroundStyle(VercelTheme.blue)
                    .frame(minHeight: VercelTheme.minTouch)
            }

            if recentRecords.isEmpty {
                Text("還沒有紀錄。完成一次比價後會出現在這裡。")
                    .font(VercelTheme.body(.subheadline))
                    .foregroundStyle(VercelTheme.secondary)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(alignment: .top) {
                        Rectangle().fill(VercelTheme.hairline).frame(height: 1)
                    }
            } else {
                ForEach(recentRecords) { record in
                    Button {
                        appState.reopen(record)
                    } label: {
                        HStack(alignment: .center, spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(record.keyword)
                                    .font(VercelTheme.body(.body, weight: .medium))
                                    .foregroundStyle(VercelTheme.inkStrong)
                                    .lineLimit(1)
                                if let lowest = record.lowestQuote {
                                    Text("\(lowest.platform.shortName)  \(PriceCalculator.display(lowest.amount))")
                                        .font(VercelTheme.mono(.caption))
                                        .foregroundStyle(VercelTheme.secondary)
                                }
                            }
                            Spacer()
                            if record.lowestQuote != nil {
                                LowestPriceBadge()
                            }
                        }
                        .padding(.vertical, 14)
                        .overlay(alignment: .top) {
                            Rectangle().fill(VercelTheme.hairline).frame(height: 1)
                        }
                    }
                    .buttonStyle(.plain)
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
